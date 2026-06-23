import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../storage/token_storage.dart';

class ApiClient {
  late final Dio dio;
  
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8080';
      }
    } catch (_) {}
    return 'http://localhost:8080';
  }

  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        // If 401 Unauthorized and we are not trying to log in/register
        if (error.response?.statusCode == 401 && 
            !error.requestOptions.path.contains('/api/auth/')) {
          
          final refreshToken = await TokenStorage.getRefreshToken();
          if (refreshToken != null) {
            try {
              // Try refreshing access token
              final refreshResponse = await Dio(BaseOptions(baseUrl: baseUrl)).post(
                '/api/auth/refresh',
                data: {'refreshToken': refreshToken},
              );
              
              if (refreshResponse.statusCode == 200) {
                final data = refreshResponse.data['data'];
                final newAccessToken = data['accessToken'];
                final newRefreshToken = data['refreshToken'];
                
                await TokenStorage.saveTokens(newAccessToken, newRefreshToken);
                
                // Retry original request with new token
                final options = error.requestOptions;
                options.headers['Authorization'] = 'Bearer $newAccessToken';
                
                final response = await dio.fetch(options);
                return handler.resolve(response);
              }
            } catch (e) {
              // Refresh failed, clear tokens
              await TokenStorage.clear();
            }
          }
        }
        return handler.next(error);
      },
    ));
  }
}
