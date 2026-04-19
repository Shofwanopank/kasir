
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  
  bool get isLoggedIn => _isLoggedIn;
  
  void login(String username, String password) {
    // Sederhana: username "admin", password "admin123"
    if (username == '1' && password == '12') {
      _isLoggedIn = true;
      notifyListeners();
    } else {
      throw Exception('Username atau password salah!');
    }
  }
  
  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}