import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = true;
  String _userName = 'Sam Nshuti';
  String _userEmail = 'nshutisam61@gmail.com';
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName;
  String get userEmail => _userEmail;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    _isAuthenticated = await AuthService.isLoggedIn();
    _userName = await AuthService.getUserName();
    _userEmail = await AuthService.getUserEmail();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (email.trim().isEmpty || password.length < 6) {
        throw Exception('Please provide a valid email and 6+ character password.');
      }
      await AuthService.signIn(email.trim(), password);
      _isAuthenticated = true;
      _userEmail = email.trim();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (name.trim().isEmpty || email.trim().isEmpty || password.length < 6) {
        throw Exception('Please fill all fields with valid information.');
      }
      await AuthService.signUp(name.trim(), email.trim(), password);
      _isAuthenticated = true;
      _userName = name.trim();
      _userEmail = email.trim();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.signOut();
    _isAuthenticated = false;
    notifyListeners();
  }
}
