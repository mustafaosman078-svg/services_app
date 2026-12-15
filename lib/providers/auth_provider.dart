import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    _authService.currentUser != null
        ? _listenToUser(_authService.currentUser!.uid)
        : null;
  }

  void _listenToUser(String uid) {
    _user = _authService.currentUser;
    _firestoreService.getUserStream(uid).listen((snapshot) async {
      if (snapshot.exists) {
        _userModel = UserModel.fromMap(
          snapshot.data() as Map<String, dynamic>,
          uid,
        );
        _error = null;
        notifyListeners();
      } else {
        try {
          await FirebaseFirestore.instance.collection('users').doc(uid).set({
            'name': _user?.displayName ?? _user?.email?.split('@').first ?? 'مستخدم',
            'email': _user?.email ?? '',
            'balance': 500.0,
          });
        } catch (e) {
          // لا نعرض الخطأ هنا، بل نتجاهله مؤقتاً
        }
      }
    }, onError: (e) {
      // نتجاهل خطأ القراءة الأولي إذا كان المستخدم مسجلاً
      if (_userModel == null) {
        _error = null;
      }
      notifyListeners();
    });
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.signIn(email, password);
      _listenToUser(_authService.currentUser!.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.signUp(name, email, password);
      _listenToUser(_authService.currentUser!.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _userModel = null;
    _error = null;
    notifyListeners();
  }

  Future<void> performService(String serviceName, double cost) async {
    if (_userModel == null || _userModel!.balance < cost) return;
    double newBalance = _userModel!.balance - cost;
    await _firestoreService.updateBalanceAndLog(
      uid: _userModel!.uid,
      newBalance: newBalance,
      serviceName: serviceName,
      amount: cost,
    );
  }
}