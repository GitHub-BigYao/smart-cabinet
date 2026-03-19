import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/config.dart';

/// API 服务类
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _client = http.Client();

  /// 解析 response 中的值，支持嵌套路径如 data.token
  dynamic _parsePath(dynamic data, String path) {
    final keys = path.split('.');
    dynamic result = data;
    for (final key in keys) {
      if (result is Map && result.containsKey(key)) {
        result = result[key];
      } else {
        return null;
      }
    }
    return result;
  }

  /// 构建完整 URL
  String _buildUrl(String path, {Map<String, String>? queryParams}) {
    String url = appConfig.serverUrl;
    if (!url.endsWith('/') && !path.startsWith('/')) {
      url += '/';
    }
    url += path;
    if (queryParams != null && queryParams.isNotEmpty) {
      final params = queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
      url += '?$params';
    }
    return url;
  }

  /// 获取 Header
  Map<String, String> _getHeaders({bool withToken = false, String? token, String? tokenType}) {
    final headers = {'Content-Type': 'application/json'};
    if (withToken && token != null && tokenType?.toLowerCase() == 'header') {
      final fieldName = appConfig.barcodeTokenField;
      headers[fieldName] = token;
    }
    return headers;
  }

  /// 测试登录接口
  Future<Map<String, dynamic>> testLogin(String username, String password) async {
    final url = _buildUrl(appConfig.loginPath);
    final body = {
      appConfig.loginUsernameField: username,
      appConfig.loginPasswordField: password,
    };

    try {
      final response = await _client.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'body': jsonDecode(response.body),
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// 执行登录
  Future<bool> login(String username, String password) async {
    final result = await testLogin(username, password);
    if (result['success'] && result['body'] != null) {
      final body = result['body'];
      final token = _parsePath(body, appConfig.loginTokenPath);
      final userId = _parsePath(body, appConfig.loginUserIdPath);
      
      if (token != null) {
        appConfig.token = token.toString();
        appConfig.userId = userId is int ? userId : int.tryParse(userId.toString()) ?? 0;
        return true;
      }
    }
    return false;
  }

  /// 测试条码查询接口
  Future<Map<String, dynamic>> testBarcode(String barcode, String token) async {
    final url = _buildUrl(appConfig.barcodePath, queryParams: {'code': barcode});
    final headers = _getHeaders(withToken: true, token: token, tokenType: appConfig.barcodeTokenType);
    
    // 如果是 body 或 query 方式
    if (appConfig.barcodeTokenType.toLowerCase() == 'body') {
      return {'error': 'Body 方式暂未实现'};
    }
    if (appConfig.barcodeTokenType.toLowerCase() == 'query') {
      return {'error': 'Query 方式暂未实现'};
    }

    try {
      final response = await _client.get(Uri.parse(url), headers: headers);
      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'body': jsonDecode(response.body),
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 查询条码
  Future<Map<String, dynamic>?> queryBarcode(String barcode) async {
    final result = await testBarcode(barcode, appConfig.token);
    if (result['success'] && result['body'] != null) {
      return result['body'];
    }
    return null;
  }

  /// 测试提交记录接口
  Future<Map<String, dynamic>> testRecord({
    required String barcode,
    required bool isIn,
    required String token,
  }) async {
    final url = _buildUrl(appConfig.recordPath);
    final body = {
      appConfig.recordUserIdField: 'test_user_id',
      appConfig.recordBarcodeField: barcode,
      appConfig.recordTypeField: isIn ? appConfig.recordInValue : appConfig.recordOutValue,
      appConfig.recordDeviceIdField: appConfig.deviceId,
      appConfig.recordDeviceNameField: appConfig.deviceName,
    };
    
    final headers = _getHeaders(withToken: true, token: token, tokenType: appConfig.recordTokenType);

    try {
      final response = await _client.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'body': jsonDecode(response.body),
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// 提交记录
  Future<bool> submitRecord({
    required String barcode,
    required bool isIn,
  }) async {
    final result = await testRecord(
      barcode: barcode,
      isIn: isIn,
      token: appConfig.token,
    );
    return result['success'] ?? false;
  }

  void dispose() {
    _client.close();
  }
}