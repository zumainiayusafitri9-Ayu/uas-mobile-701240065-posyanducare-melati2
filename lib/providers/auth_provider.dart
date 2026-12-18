
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLogin = false;
  bool _isLoading = true;

  bool get isLogin => _isLogin;
  bool get isLoading => _isLoading;

  // Memeriksa status login ketika aplikasi dibuka
  Future<void> cekStatusLogin() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();

      _isLogin = prefs.getBool('isLogin') ?? false;
    } catch (e) {
      _isLogin = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menyimpan status ketika login berhasil
  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLogin', true);

    _isLogin = true;
    notifyListeners();
  }

  // Menghapus status ketika logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLogin', false);

    _isLogin = false;
    notifyListeners();
  }
}
