import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/error_handler.dart';
import '../constants/app_constants.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  final AuthService _authService = AuthService();

  AuthProvider() {
    _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    await ErrorHandler.handleAsyncOperation(
      () async {
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString(AppConstants.keyCurrentUser);
        if (userJson != null) {
          _currentUser = await _authService.getCurrentUser();
          notifyListeners();
        }
      },
      context: 'AuthProvider._loadUserFromStorage',
      onError: (error) {
        _error = error.message;
        notifyListeners();
      },
    );
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ErrorHandler.handleAsyncOperation(
      () async {
        final user = await _authService.login(email, password);
        if (user != null) {
          _currentUser = user;
          await _saveUserToStorage(user);
          return true;
        } else {
          throw AuthenticationException(AppConstants.invalidCredentials);
        }
      },
      context: 'AuthProvider.login',
      defaultValue: false,
      onError: (error) {
        _error = error.message;
      },
    );

    _isLoading = false;
    notifyListeners();
    return result ?? false;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserType userType,
    String? location,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ErrorHandler.handleAsyncOperation(
      () async {
        final user = await _authService.register(
          name: name,
          email: email,
          password: password,
          phone: phone,
          userType: userType,
          location: location,
        );

        if (user != null) {
          _currentUser = user;
          await _saveUserToStorage(user);
          return true;
        } else {
          throw ValidationException('Error al registrar usuario');
        }
      },
      context: 'AuthProvider.register',
      defaultValue: false,
      onError: (error) {
        _error = error.message;
      },
    );

    _isLoading = false;
    notifyListeners();
    return result ?? false;
  }

  Future<void> logout() async {
    await ErrorHandler.handleAsyncOperation(
      () async {
        await _authService.logout();
        _currentUser = null;
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(AppConstants.keyCurrentUser);
        await prefs.remove(AppConstants.keyAuthToken);
        notifyListeners();
      },
      context: 'AuthProvider.logout',
      onError: (error) {
        _error = error.message;
        notifyListeners();
      },
    );
  }

  Future<void> updateProfile(User updatedUser) async {
    _isLoading = true;
    notifyListeners();

    await ErrorHandler.handleAsyncOperation(
      () async {
        final user = await _authService.updateProfile(updatedUser);
        if (user != null) {
          _currentUser = user;
          await _saveUserToStorage(user);
        } else {
          throw ValidationException('Error al actualizar perfil');
        }
      },
      context: 'AuthProvider.updateProfile',
      onError: (error) {
        _error = error.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveUserToStorage(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyCurrentUser, user.id);
    await prefs.setString(AppConstants.keyAuthToken, 'demo_token_${user.id}');
    await prefs.setString(AppConstants.keyLastLoginDate, DateTime.now().toIso8601String());
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}