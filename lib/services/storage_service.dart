import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/config.dart';

/// 本地存储服务
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _configKey = 'app_config';

  /// 保存配置
  Future<bool> saveConfig(AppConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_configKey, jsonEncode(config.toJson()));
  }

  /// 加载配置
  Future<AppConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_configKey);
    if (jsonStr != null) {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      appConfig.fromJson(json);
    }
    return appConfig;
  }

  /// 清除配置（退出登录时用）
  Future<bool> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    appConfig.token = '';
    appConfig.userId = 0;
    return prefs.remove(_configKey);
  }

  /// 检查是否已配置
  Future<bool> isConfigured() async {
    await loadConfig();
    return appConfig.isConfigured;
  }

  /// 检查是否已登录
  Future<bool> isLoggedIn() async {
    await loadConfig();
    return appConfig.isLoggedIn;
  }
}