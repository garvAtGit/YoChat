import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../services/cache_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DataService _dataService = DataService();

  User? _user;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  StreamSubscription? _userDataSub;

  User? get user => _user;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _authService.authStateChanges.listen((newUser) async {
      _user = newUser;
      _userDataSub?.cancel();
      
      if (newUser != null) {
        // Step 1: Attempt to load from L1 Cache (Hive) instantly
        _userData = CacheService.getCachedUser(newUser.uid);
        if (_userData != null) {
          _isLoading = false;
          notifyListeners();
        }

        // Step 2: Subscribe to L2 Data (Firestore) for real-time updates
        _userDataSub = _dataService.getUserData(newUser.uid).listen((data) {
          _userData = data;
          _isLoading = false;
          // Step 3: Update L1 Cache for next launch
          if (data != null) CacheService.cacheUser(newUser.uid, data);
          notifyListeners();
        });
      } else {
        _userData = null;
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _userDataSub?.cancel();
    super.dispose();
  }

  Future<void> login(String email, String password) async {
    await _authService.login(email, password);
  }

  Future<void> signUp(String email, String password, String handle, String displayName, String bio) async {
    await _authService.signUp(email, password, handle, displayName, bio);
  }

  Future<void> logout() async {
    _userDataSub?.cancel();
    await _authService.logout();
  }
}
