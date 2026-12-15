
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLogin = false;

  bool get isLogin => _isLogin;

  // Setiap aplikasi dibuka, status login diatur ulang
  Future<void> cekStatusLogin() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLogin', false);

    _isLogin = false;
    notifyListeners();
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