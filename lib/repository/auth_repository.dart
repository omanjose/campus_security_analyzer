import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import '../models/user_model.dart';
import '../models/users.dart';
import '../utils/failures.dart';

class AuthRepository {
  final Box _userBox = Hive.box('userBox');
  static const String _currentUserKey = 'currentUser';
  static const String _usersKey = 'users';

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
  }) async {
    try {
      final users = _getAllUsers();

      if (users.any((u) => u.email == email)) {
        throw const AuthFailure('Email already exists');
      }

      final user = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        fullName: fullName,
        studentId: studentId,
        passwordHash: _hashPassword(password),
      );

      users.add(user);
      await _userBox.put(_usersKey, users.map((u) => u.toJson()).toList());
      await _userBox.put(_currentUserKey, user.toJson());

      return user;
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure('Sign up failed: \$e');
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final users = _getAllUsers();
      final passwordHash = _hashPassword(password);

      final user = users.firstWhere(
            (u) => u.email == email && u.passwordHash == passwordHash,
        orElse: () => throw const AuthFailure('Invalid credentials'),
      );

      await _userBox.put(_currentUserKey, user.toJson());
      return user;
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure('Login failed: \$e');
    }
  }

  Future<void> logout() async {
    try {
      await _userBox.delete(_currentUserKey);
    } catch (e) {
      throw AuthFailure('Logout failed: \$e');
    }
  }

  UserModel? getCurrentUser() {
    try {
      final userData = _userBox.get(_currentUserKey);
      if (userData == null) return null;
      return UserModel.fromJson(Map<String, dynamic>.from(userData));
    } catch (e) {
      return null;
    }
  }

  List<UserModel> _getAllUsers() {
    try {
      final usersData = _userBox.get(_usersKey, defaultValue: []);
      return (usersData as List)
          .map((u) => UserModel.fromJson(Map<String, dynamic>.from(u)))
          .toList();
    } catch (e) {
      return [];
    }
  }
}