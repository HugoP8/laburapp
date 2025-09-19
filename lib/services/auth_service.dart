import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = 'https://api.laburapp.com';

  Future<User?> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'demo@laburapp.com' && password == 'demo123') {
      final user = User(
        id: '1',
        name: 'Usuario Demo',
        email: email,
        phone: '+1234567890',
        userType: UserType.both,
        location: 'Ciudad de México',
        bio: 'Usuario de demostración para LaburApp',
        rating: 4.5,
        completedJobs: 25,
        isVerified: true,
        joinedAt: DateTime.now().subtract(const Duration(days: 30)),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', 'demo_token_123');
      await prefs.setString('user_data', jsonEncode(user.toJson()));

      return user;
    }

    return null;
  }

  Future<User?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserType userType,
    String? location,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      phone: phone,
      userType: userType,
      location: location,
      rating: null,
      completedJobs: 0,
      joinedAt: DateTime.now(),
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', 'token_${user.id}');
    await prefs.setString('user_data', jsonEncode(user.toJson()));

    return user;
  }

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user_data');

      if (userData != null) {
        final json = jsonDecode(userData);
        return User.fromJson(json);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  Future<User?> updateProfile(User user) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user.toJson()));

    return user;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') != null;
  }
}