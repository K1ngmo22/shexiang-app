import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

/// 认证服务类
class AuthService {
  static const String _passwordKey = 'app_password';
  static const String _isFirstLaunchKey = 'is_first_launch';

  /// 检查是否是首次启动
  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isFirstLaunchKey) ?? true;
  }

  /// 设置密码
  Future<void> setPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final hashedPassword = _hashPassword(password);
    await prefs.setString(_passwordKey, hashedPassword);
    await prefs.setBool(_isFirstLaunchKey, false);
  }

  /// 验证密码
  Future<bool> verifyPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_passwordKey);
    if (storedHash == null) return false;
    return storedHash == _hashPassword(password);
  }

  /// 修改密码
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (await verifyPassword(oldPassword)) {
      await setPassword(newPassword);
      return true;
    }
    return false;
  }

  /// 密码加密（使用 SHA-256）
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// 检查密码是否已设置
  Future<bool> hasPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_passwordKey);
  }
}
