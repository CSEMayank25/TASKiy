import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/datasources/firebase_datasource.dart';

class AuthController extends ChangeNotifier {
  final FirebaseDataSource _dataSource = FirebaseDataSource();
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  User? get user => _dataSource.currentUser;

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  Future<bool> handleGoogleSignIn() async {
    setLoading(true);
    try {
      UserCredential? creds = await _dataSource.signInWithGoogle();
      setLoading(false);
      return creds != null;
    } catch (e) {
      setLoading(false);
      return false;
    }
  }

  Future<bool> handleSignUp(String email, String password, String name) async {
    setLoading(true);
    try {
      await _dataSource.signUp(email, password, name);
      setLoading(false);
      return true;
    } catch (e) {
      setLoading(false);
      return false;
    }
  }

  Future<bool> handleLogin(String email, String password) async {
    setLoading(true);
    try {
      await _dataSource.login(email, password);
      setLoading(false);
      return true;
    } catch (e) {
      setLoading(false);
      return false;
    }
  }

  Future<void> handleLogout() async {
    await _dataSource.logout();
    notifyListeners();
  }
}