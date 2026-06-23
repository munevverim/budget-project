import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../core/network/api_client.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../models/dashboard_data.dart';
import '../models/budget.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  DashboardData? _dashboardData;
  List<Account> _accounts = [];
  List<Category> _categories = [];
  List<BudgetModel> _budgets = [];
  bool _isLoading = false;
  String? _errorMessage;

  DashboardData? get dashboardData => _dashboardData;
  List<Account> get accounts => _accounts;
  List<Category> get categories => _categories;
  List<BudgetModel> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait([
        fetchDashboard(silent: true),
        fetchAccounts(silent: true),
        fetchCategories(silent: true),
        fetchBudgets(silent: true),
      ]);
    } catch (e) {
      _errorMessage = 'Veriler yüklenirken bir hata oluştu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDashboard({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _apiClient.dio.get('/api/mobile/home');
      if (response.statusCode == 200 && response.data['success'] == true) {
        _dashboardData = DashboardData.fromJson(response.data['data']);
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (e) {
      _errorMessage = 'Dashboard verisi yüklenemedi.';
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> fetchAccounts({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _apiClient.dio.get('/api/accounts');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List? ?? [];
        _accounts = list.map((i) => Account.fromJson(i)).toList();
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (_) {
      _errorMessage = 'Hesaplar yüklenemedi.';
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> fetchCategories({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _apiClient.dio.get('/api/categories');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List? ?? [];
        _categories = list.map((i) => Category.fromJson(i)).toList();
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (_) {
      _errorMessage = 'Kategoriler yüklenemedi.';
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> fetchBudgets({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final monthStr = DateFormat('yyyy-MM').format(DateTime.now());
      final response = await _apiClient.dio.get('/api/budgets', queryParameters: {'month': monthStr});
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List? ?? [];
        _budgets = list.map((i) => BudgetModel.fromJson(i)).toList();
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (_) {
      _errorMessage = 'Bütçeler yüklenemedi.';
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> createAccount(String name, String type, double balance, String currency) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.dio.post('/api/accounts', data: {
        'name': name,
        'type': type,
        'balance': balance,
        'currency': currency,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        await loadAllData();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (_) {
      _errorMessage = 'Hesap eklenirken bir hata oluştu.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> createTransaction({
    required int accountId,
    required String type,
    required double amount,
    required String description,
    required String transactionDate,
    required int categoryId,
    int? targetAccountId,
    List<int>? imageBytes,
    String? imageName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? receiptUrl;
      if (imageBytes != null && imageName != null) {
        final formData = FormData.fromMap({
          'file': MultipartFile.fromBytes(
            imageBytes,
            filename: imageName,
          ),
        });
        final uploadResponse = await _apiClient.dio.post('/api/upload', data: formData);
        if (uploadResponse.statusCode == 200 && uploadResponse.data['success'] == true) {
          receiptUrl = uploadResponse.data['data'] as String;
        } else {
          _errorMessage = 'Fotoğraf yüklenemedi.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }

      final response = await _apiClient.dio.post('/api/transactions', data: {
        'accountId': accountId,
        'type': type,
        'amount': amount,
        'description': description,
        'transactionDate': transactionDate,
        'categoryId': categoryId,
        'targetAccountId': targetAccountId,
        'receiptUrl': receiptUrl,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        await loadAllData();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (_) {
      _errorMessage = 'İşlem eklenirken bir hata oluştu.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> setBudget(int categoryId, double limitAmount) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final monthStr = DateFormat('yyyy-MM').format(DateTime.now());
      final response = await _apiClient.dio.post('/api/budgets', data: {
        'categoryId': categoryId,
        'limitAmount': limitAmount,
        'month': monthStr,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        await loadAllData();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = _parseError(e);
    } catch (_) {
      _errorMessage = 'Bütçe güncellenirken bir hata oluştu.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<Category?> predictCategory(String description) async {
    if (description.trim().isEmpty) return null;
    try {
      final response = await _apiClient.dio.get(
        '/api/ai/predict-category',
        queryParameters: {'description': description},
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        return Category.fromJson(response.data['data']);
      }
    } catch (_) {}
    return null;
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
