/// 全局配置模型
class AppConfig {
  // 设备信息
  String deviceId = '';      // 设备编号
  String deviceName = '';    // 设备名称

  // 服务器信息
  String serverUrl = '';     // 服务器地址，如 https://api.example.com

  // ========== 登录接口配置 ==========
  String loginPath = '';               // 登录接口路径，如 /api/login
  String loginUsernameField = '';      // 用户名字段
  String loginPasswordField = '';      // 密码字段
  String loginTokenPath = '';          // Token 取值位置，如 data.token
  String loginUserIdPath = '';         // 用户ID取值位置，如 data.userId

  // ========== 条码查询接口配置 ==========
  String barcodePath = '';             // 条码查询接口路径
  String barcodeTokenType = '';        // Token 携带方式：header/body/query
  String barcodeTokenField = '';       // Token 字段名
  List<String> barcodeDisplayFields = [];  // 显示字段列表

  // ========== 提交记录接口配置 ==========
  String recordPath = '';              // 提交记录接口路径
  String recordTokenType = '';         // Token 携带方式
  String recordTokenField = '';        // Token 字段名
  String recordUserIdField = '';       // 用户编号字段
  String recordBarcodeField = '';      // 条码值字段
  String recordTypeField = '';         // 操作类型字段
  String recordInValue = '';           // 入库值
  String recordOutValue = '';          // 出库值
  String recordDeviceIdField = '';     // 设备编号字段
  String recordDeviceNameField = '';   // 设备名称字段

  // 运行时状态
  String token = '';       // 登录后的 token
  int userId = 0;          // 登录后的用户ID

  /// 转换为 JSON
  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    'deviceName': deviceName,
    'serverUrl': serverUrl,
    'loginPath': loginPath,
    'loginUsernameField': loginUsernameField,
    'loginPasswordField': loginPasswordField,
    'loginTokenPath': loginTokenPath,
    'loginUserIdPath': loginUserIdPath,
    'barcodePath': barcodePath,
    'barcodeTokenType': barcodeTokenType,
    'barcodeTokenField': barcodeTokenField,
    'barcodeDisplayFields': barcodeDisplayFields,
    'recordPath': recordPath,
    'recordTokenType': recordTokenType,
    'recordTokenField': recordTokenField,
    'recordUserIdField': recordUserIdField,
    'recordBarcodeField': recordBarcodeField,
    'recordTypeField': recordTypeField,
    'recordInValue': recordInValue,
    'recordOutValue': recordOutValue,
    'recordDeviceIdField': recordDeviceIdField,
    'recordDeviceNameField': recordDeviceNameField,
  };

  /// 从 JSON 加载
  void fromJson(Map<String, dynamic> json) {
    deviceId = json['deviceId'] ?? '';
    deviceName = json['deviceName'] ?? '';
    serverUrl = json['serverUrl'] ?? '';
    loginPath = json['loginPath'] ?? '';
    loginUsernameField = json['loginUsernameField'] ?? '';
    loginPasswordField = json['loginPasswordField'] ?? '';
    loginTokenPath = json['loginTokenPath'] ?? '';
    loginUserIdPath = json['loginUserIdPath'] ?? '';
    barcodePath = json['barcodePath'] ?? '';
    barcodeTokenType = json['barcodeTokenType'] ?? '';
    barcodeTokenField = json['barcodeTokenField'] ?? '';
    barcodeDisplayFields = List<String>.from(json['barcodeDisplayFields'] ?? []);
    recordPath = json['recordPath'] ?? '';
    recordTokenType = json['recordTokenType'] ?? '';
    recordTokenField = json['recordTokenField'] ?? '';
    recordUserIdField = json['recordUserIdField'] ?? '';
    recordBarcodeField = json['recordBarcodeField'] ?? '';
    recordTypeField = json['recordTypeField'] ?? '';
    recordInValue = json['recordInValue'] ?? '';
    recordOutValue = json['recordOutValue'] ?? '';
    recordDeviceIdField = json['recordDeviceIdField'] ?? '';
    recordDeviceNameField = json['recordDeviceNameField'] ?? '';
  }

  /// 是否已配置完成
  bool get isConfigured =>
      deviceId.isNotEmpty &&
      deviceName.isNotEmpty &&
      serverUrl.isNotEmpty &&
      loginPath.isNotEmpty &&
      barcodePath.isNotEmpty &&
      recordPath.isNotEmpty;

  /// 是否已登录
  bool get isLoggedIn => token.isNotEmpty && userId > 0;
}

/// 全局配置实例
final appConfig = AppConfig();