import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  Respondent? _respondent;
  bool _isLoading = false;
  String? _error;

  Respondent? get respondent => _respondent;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _respondent != null;

  Future<bool> checkAuth() async {
    final loggedIn = await ApiService.isLoggedIn();
    if (loggedIn) {
      _respondent = await ApiService.getProfile();
      notifyListeners();
    }
    return loggedIn;
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.login(email: email, password: password);
    _isLoading = false;

    if (result['success']) {
      _respondent = await ApiService.getProfile();
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required int age,
    required String gender,
    required String location,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService.register(
      name: name,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
      age: age,
      gender: gender,
      location: location,
    );
    _isLoading = false;

    if (result['success']) {
      _respondent = await ApiService.getProfile();
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await ApiService.logout();
    _respondent = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
