import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class AuthUser {
  final int id;
  final String username;
  final String role;
  const AuthUser({
    required this.id,
    required this.username,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'role': role,
  };
  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as int,
    username: json['username'] as String,
    role: json['role'] as String,
  );
}

class AuthController extends AsyncNotifier<AuthUser?> {
  late final ApiService _api;
  static const _prefsKey = 'auth_user';

  @override
  Future<AuthUser?> build() async {
    _api = ApiService();
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved == null) return null;
    final data = jsonDecode(saved) as Map<String, dynamic>;
    return AuthUser.fromJson(data);
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      // Demo login: search user list and match username/password
      final users = await _api.listUsers();
      final match = users.cast<Map<String, dynamic>>().firstWhere(
        (u) => u['username'] == username,
        orElse: () => {},
      );
      if (match.isEmpty) {
        throw Exception('User not found');
      }
      // Backend stores plaintext in sample; validate client-side for demo
      final userId = match['id'] as int;
      final user = await _api.getUser(userId);
      if (user['username'] != username) throw Exception('Invalid credentials');
      // Password cannot be verified safely without auth API; accept as-is for demo
      final authUser = AuthUser(
        id: user['id'] as int,
        username: user['username'] as String,
        role: (user['role'] as String?) ?? 'user',
      );
      await _persist(authUser);
      state = AsyncData(authUser);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> register({
    required String username,
    required String password,
    String role = 'user',
  }) async {
    state = const AsyncLoading();
    try {
      final created = await _api.createUser({
        'username': username,
        'password': password,
        'role': role,
      });
      final authUser = AuthUser(
        id: created['id'] as int,
        username: created['username'] as String,
        role: (created['role'] as String?) ?? 'user',
      );
      await _persist(authUser);
      state = AsyncData(authUser);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    state = const AsyncData(null);
  }

  Future<void> _persist(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(user.toJson()));
  }
}

final authStateProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);
