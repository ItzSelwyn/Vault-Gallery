import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PasswordService {
  static const _storage = FlutterSecureStorage();
  static const _passwordKey = 'vault_password_hash';

  /// Hash password using SHA-256
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Save hashed password
  static Future<void> savePassword(String password) async {
    final hash = hashPassword(password);
    await _storage.write(key: _passwordKey, value: hash);
  }

  /// Check if password already exists
  static Future<bool> hasPassword() async {
    final stored = await _storage.read(key: _passwordKey);
    return stored != null;
  }

  /// Verify entered password
  static Future<bool> verifyPassword(String input) async {
    final storedHash = await _storage.read(key: _passwordKey);
    if (storedHash == null) return false;
    return hashPassword(input) == storedHash;
  }
}
