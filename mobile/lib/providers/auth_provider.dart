import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  
  UserSummary? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  UserSummary? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();
    
    final token = await TokenStorage.getAccessToken();
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final fullName = prefs.getString('user_fullname');
    final id = prefs.getInt('user_id');

    if (token != null && email != null && fullName != null && id != null) {
      _user = UserSummary(id: id, fullName: fullName, email: email);
      _isAuthenticated = true;
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post('/api/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final accessToken = data['accessToken'] as String;
        final refreshToken = data['refreshToken'] as String;
        
        final userMap = data['user'] as Map<String, dynamic>;
        _user = UserSummary.fromJson(userMap);

        await TokenStorage.saveTokens(accessToken, refreshToken);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', _user!.id);
        await prefs.setString('user_email', _user!.email);
        await prefs.setString('user_fullname', _user!.fullName);

        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (e) {
      _errorMessage = 'Giriş yapılırken beklenmedik bir hata oluştu.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(
    String fullName,
    String email,
    String password,
    double monthlyIncome,
    String currency,
    double savingTargetPercentage,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post('/api/auth/register', data: {
        'fullName': fullName,
        'email': email,
        'password': password,
        'monthlyIncome': monthlyIncome,
        'currency': currency,
        'savingTargetPercentage': savingTargetPercentage,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final accessToken = data['accessToken'] as String;
        final refreshToken = data['refreshToken'] as String;

        final userMap = data['user'] as Map<String, dynamic>;
        _user = UserSummary.fromJson(userMap);

        await TokenStorage.saveTokens(accessToken, refreshToken);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', _user!.id);
        await prefs.setString('user_email', _user!.email);
        await prefs.setString('user_fullname', _user!.fullName);

        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (e) {
      _errorMessage = 'Kayıt olunurken beklenmedik bir hata oluştu.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_user != null) {
        await _apiClient.dio.post('/api/auth/logout', data: {
          'email': _user!.email,
        });
      }
    } catch (_) {}

    await TokenStorage.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('user_fullname');

    _user = null;
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }

  String _parseError(DioException e) {
    if (e.response != null && e.response?.data != null) {
      final data = e.response?.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'].toString();
      }
    }
    return 'Sunucuyla iletişim kurulurken bir hata oluştu.';
  }
}
