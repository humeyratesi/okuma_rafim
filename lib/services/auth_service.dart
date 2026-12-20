import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  final String id;
  final String name;
  final String email;
  final String readingGoal;
  final int readingGoalCount;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.readingGoal,
    required this.readingGoalCount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'readingGoal': readingGoal,
      'readingGoalCount': readingGoalCount,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      readingGoal: json['readingGoal']?.toString() ?? 'Ayda 1 kitap',
      readingGoalCount: (json['readingGoalCount'] as num?)?.toInt() ?? 1,
    );
  }
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String _usersKey = 'registered_users';
  static const String _currentUserKey = 'current_user_id';

  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;

  final Random _random = Random.secure();

  String _saltOlustur() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Encode(bytes);
  }

  String _sifreHashle(String salt, String password) {
    final bytes = utf8.encode('$salt$password');
    return sha256.convert(bytes).toString();
  }

  Future<List<Map<String, dynamic>>> _kullanicilariGetir() async {
    final prefs = await SharedPreferences.getInstance();
    final kayitlar = prefs.getString(_usersKey);

    if (kayitlar == null) return [];

    final List<dynamic> decoded = jsonDecode(kayitlar);

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> _kullanicilariKaydet(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<AuthUser> kayitOl({
    required String name,
    required String email,
    required String password,
    required String readingGoal,
    required int readingGoalCount,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _kullanicilariGetir();

    final emailExists = users.any((user) => user['email'] == normalizedEmail);

    if (emailExists) {
      throw Exception('Bu e-posta adresi zaten kayıtlı.');
    }

    final salt = _saltOlustur();
    final passwordHash = _sifreHashle(salt, password);

    final newUser = AuthUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      email: normalizedEmail,
      readingGoal: readingGoal,
      readingGoalCount: readingGoalCount,
    );

    users.add({
      ...newUser.toJson(),
      'salt': salt,
      'passwordHash': passwordHash,
    });

    await _kullanicilariKaydet(users);
    await _oturumAc(newUser);

    return newUser;
  }

  Future<AuthUser> girisYap({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _kullanicilariGetir();

    for (final user in users) {
      if (user['email'] == normalizedEmail) {
        final salt = user['salt']?.toString() ?? '';
        final savedHash = user['passwordHash']?.toString() ?? '';
        final enteredHash = _sifreHashle(salt, password);

        if (savedHash != enteredHash) {
          throw Exception('E-posta veya şifre hatalı.');
        }

        final loggedInUser = AuthUser.fromJson(user);
        await _oturumAc(loggedInUser);

        return loggedInUser;
      }
    }

    throw Exception('E-posta veya şifre hatalı.');
  }

  Future<void> _oturumAc(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();

    _currentUser = user;
    await prefs.setString(_currentUserKey, user.id);
  }

  Future<AuthUser?> oturumuKontrolEt() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_currentUserKey);

    if (userId == null) {
      _currentUser = null;
      return null;
    }

    final users = await _kullanicilariGetir();

    for (final user in users) {
      if (user['id'] == userId) {
        _currentUser = AuthUser.fromJson(user);
        return _currentUser;
      }
    }

    _currentUser = null;
    await prefs.remove(_currentUserKey);
    return null;
  }

  Future<void> cikisYap() async {
    final prefs = await SharedPreferences.getInstance();

    _currentUser = null;
    await prefs.remove(_currentUserKey);
  }
}
