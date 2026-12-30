import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utilities/app_mode.dart';
import '../utilities/demo_data.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AppUser? _profile;
  bool _isLoading = true;
  String? _error;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;

  AppUser? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _profile != null;
  String? get role => _profile?.role;

  AuthProvider() {
    if (AppMode.isDemo) {
      _profile = DemoData.citizen; // default demo role
      _isLoading = false;
      return;
    }
    _authSub = _authService.authStateChanges.listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    _profileSub?.cancel();
    if (user == null) {
      _profile = null;
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    _profileSub = _authService.watchUserProfile(user.uid).listen((profile) {
      _profile = profile;
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  void setDemoRole(String role) {
    if (!AppMode.isDemo) return;
    switch (role) {
      case 'ADMIN':
        _profile = DemoData.admin;
        break;
      case 'AUTHORITY':
        _profile = DemoData.authority;
        break;
      default:
        _profile = DemoData.citizen;
    }
    notifyListeners();
  }

  Future<void> registerCitizen({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    if (AppMode.isDemo) {
      _profile = DemoData.citizen;
      notifyListeners();
      return;
    }
    _error = null;
    await _authService.registerCitizen(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
  }

  Future<void> login({required String email, required String password}) async {
    if (AppMode.isDemo) {
      _profile = DemoData.citizen;
      notifyListeners();
      return;
    }
    _error = null;
    await _authService.login(email: email, password: password);
  }

  Future<void> resetPassword(String email) async {
    if (AppMode.isDemo) return;
    await _authService.sendPasswordReset(email);
  }

  Future<void> signOut() async {
    if (AppMode.isDemo) {
      _profile = null;
      notifyListeners();
      return;
    }
    await _authService.signOut();
  }

  Future<void> refreshProfile() async {
    if (AppMode.isDemo) return;
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    _profile = await _authService.getUserProfile(uid);
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
