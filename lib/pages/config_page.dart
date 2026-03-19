import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/config.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'splash_page.dart';

/// 接口配置页（第2步）
class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  // 服务器
  final _serverUrlController = TextEditingController();
  
  // 登录接口
  final _loginPathController = TextEditingController();
  final _loginUsernameFieldController = TextEditingController();
  final _loginPasswordFieldController = TextEditingController();
  final _loginTokenPathController = TextEditingController();
  final _loginUserIdPathController = TextEditingController();
  
  // 条码查询
  final _barcodePathController = TextEditingController();
  String _barcodeTokenType = 'header';
  final _barcodeTokenFieldController = TextEditingController();
  
  // 提交记录
  final _recordPathController = TextEditingController();
  String _recordTokenType = 'header';
  final _recordTokenFieldController = TextEditingController();
  final _recordUserIdFieldController = TextEditingController();
  final _recordBarcodeFieldController = TextEditingController();
  final _recordTypeFieldController = TextEditingController();
  final _recordInValueController = TextEditingController();
  final _recordOutValueController = TextEditingController();
  final _recordDeviceIdFieldController = TextEditingController();
  final _recordDeviceNameFieldController = TextEditingController();

  // 测试结果
  Map<String, dynamic>? _loginResult;
  Map<String, dynamic>? _barcodeResult;
  Map<String, dynamic>? _recordResult;
  Set<String> _selectedBarcodeFields = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  void _loadConfig() {
    _serverUrlController.text = appConfig.serverUrl;
    
    _loginPathController.text = appConfig.loginPath;
    _loginUsernameFieldController.text = appConfig.loginUsernameField;
    _loginPasswordFieldController.text = appConfig.loginPasswordField;
    _loginTokenPathController.text = appConfig.loginTokenPath;
    _loginUserIdPathController.text = appConfig.loginUserIdPath;
    
    _barcodePathController.text = appConfig.barcodePath;
    _barcodeTokenType = appConfig.barcodeTokenType.isEmpty ? 'header' : appConfig.barcodeTokenType;
    _barcodeTokenFieldController.text = appConfig.barcodeTokenField;
    _selectedBarcodeFields = Set<String>.from(appConfig.barcodeDisplayFields);
    
    _recordPathController.text = appConfig.recordPath;
    _recordTokenType = appConfig.recordTokenType.isEmpty ? 'header' : appConfig.recordTokenType;
    _recordTokenFieldController.text = appConfig.recordTokenField;
    _recordUserIdFieldController.text = appConfig.recordUserIdField;
    _recordBarcodeFieldController.text = appConfig.recordBarcodeField;
    _recordTypeFieldController.text = appConfig.recordTypeField;
    _recordInValueController.text = appConfig.recordInValue;
    _recordOutValueController.text = appConfig.recordOutValue;
    _recordDeviceIdFieldController.text = appConfig.recordDeviceIdField;
    _recordDeviceNameFieldController.text = appConfig.recordDeviceNameField;
  }

  void _saveToConfig() {
    appConfig.serverUrl = _serverUrlController.text.trim();
    
    appConfig.loginPath = _loginPathController.text.trim();
    appConfig.loginUsernameField = _loginUsernameFieldController.text.trim();
    appConfig.loginPasswordField = _loginPasswordFieldController.text.trim();
    appConfig.loginTokenPath = _loginTokenPathController.text.trim();
    appConfig.loginUserIdPath = _loginUserIdPathController.text.trim();
    
    appConfig.barcodePath = _barcodePathController.text.trim();
    appConfig.barcodeTokenType = _barcodeTokenType;
    appConfig.barcodeTokenField = _barcodeTokenFieldController.text.trim();
    appConfig.barcodeDisplayFields = _selectedBarcodeFields.toList();
    
    appConfig.recordPath = _recordPathController.text.trim();
    appConfig.recordTokenType = _recordTokenType;
    appConfig.recordTokenField = _recordTokenFieldController.text.trim();
    appConfig.recordUserIdField = _recordUserIdFieldController.text.trim();
    appConfig.recordBarcodeField = _recordBarcodeFieldController.text.trim();
    appConfig.recordTypeField = _recordTypeFieldController.text.trim();
    appConfig.recordInValue = _recordInValueController.text.trim();
    appConfig.recordOutValue = _recordOutValueController.text.trim();
    appConfig.recordDeviceIdField = _recordDeviceIdFieldController.text.trim();
    appConfig.recordDeviceNameField = _recordDeviceNameFieldController.text.trim();
  }

  Future<void> _testLogin() async {
    _saveToConfig();
    setState(() => _isLoading = true);
    
    _loginResult = await ApiService().testLogin('test', 'test');
    
    setState(() => _isLoading = false);
  }

  Future<void> _testBarcode() async {
    _saveToConfig();
    setState(() => _isLoading = true);
    
    _barcodeResult = await ApiService().testBarcode('TEST123', 'test_token');
    
    setState(() => _isLoading = false);
    
    // 解析返回的字段供选择
    if (_barcodeResult != null && _barcodeResult!['body'] != null) {
      final body = _barcodeResult!['body'];
      if (body is Map) {
        _showBarcodeFieldSelector(body);
      }
    }
  }

  void _showBarcodeFieldSelector(Map body) {
    final keys = body.keys.where((k) => body[k] is String || body[k] is int || body[k] is double).toList();
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('选择显示字段'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: keys.length,
              itemBuilder: (context, index) {
                final key = keys[index];
                return CheckboxListTile(
                  title: Text('$key: ${body[key]}'),
                  value: _selectedBarcodeFields.contains(key),
                  onChanged: (checked) {
                    setDialogState(() {
                      if (checked == true) {
                        _selectedBarcodeFields.add(key);
                      } else {
                        _selectedBarcodeFields.remove(key);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testRecord() async {
    _saveToConfig();
    setState(() => _isLoading = true);
    
    _recordResult = await ApiService().testRecord(
      barcode: 'TEST123',
      isIn: true,
      token: 'test_token',
    );
    
    setState(() => _isLoading = false);
  }

  Future<void> _saveConfig() async {
    _saveToConfig();
    await StorageService().saveConfig(appConfig);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('配置保存成功！')),
      );
      // 跳转到登录页
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('接口配置 (2/2)')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 服务器地址
                  _buildSection('服务器地址', [
                    TextField(
                      controller: _serverUrlController,
                      decoration: const InputDecoration(
                        labelText: '服务器地址',
                        hintText: 'https://api.example.com',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ]),
                  
                  // 登录接口
                  _buildSection('登录接口', [
                    TextField(
                      controller: _loginPathController,
                      decoration: const InputDecoration(
                        labelText: '接口地址', hintText: '/api/login', border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _loginUsernameFieldController,
                            decoration: const InputDecoration(labelText: '用户名字段', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _loginPasswordFieldController,
                            decoration: const InputDecoration(labelText: '密码字段', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _loginTokenPathController,
                            decoration: const InputDecoration(labelText: 'Token取值位置', hintText: 'data.token', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _loginUserIdPathController,
                            decoration: const InputDecoration(labelText: '用户ID取值位置', hintText: 'data.userId', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(onPressed: _testLogin, child: const Text('测试登录')),
                    if (_loginResult != null) _buildResult(_loginResult!),
                  ]),
                  
                  // 条码查询接口
                  _buildSection('条码查询接口', [
                    TextField(
                      controller: _barcodePathController,
                      decoration: const InputDecoration(
                        labelText: '接口地址', hintText: '/api/barcode', border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Token携带方式: '),
                        DropdownButton<String>(
                          value: _barcodeTokenType,
                          items: const [
                            DropdownMenuItem(value: 'header', child: Text('Header')),
                            DropdownMenuItem(value: 'body', child: Text('Body')),
                            DropdownMenuItem(value: 'query', child: Text('Query')),
                          ],
                          onChanged: (v) => setState(() => _barcodeTokenType = v!),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _barcodeTokenFieldController,
                            decoration: const InputDecoration(labelText: 'Token字段名', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(onPressed: _testBarcode, child: const Text('测试并选择显示字段')),
                    if (_selectedBarcodeFields.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('已选显示字段: ${_selectedBarcodeFields.join(", ")}', 
                          style: const TextStyle(color: Colors.green)),
                      ),
                    if (_barcodeResult != null) _buildResult(_barcodeResult!),
                  ]),
                  
                  // 提交记录接口
                  _buildSection('提交记录接口', [
                    TextField(
                      controller: _recordPathController,
                      decoration: const InputDecoration(
                        labelText: '接口地址', hintText: '/api/record', border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Token携带方式: '),
                        DropdownButton<String>(
                          value: _recordTokenType,
                          items: const [
                            DropdownMenuItem(value: 'header', child: Text('Header')),
                            DropdownMenuItem(value: 'body', child: Text('Body')),
                            DropdownMenuItem(value: 'query', child: Text('Query')),
                          ],
                          onChanged: (v) => setState(() => _recordTokenType = v!),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _recordTokenFieldController,
                            decoration: const InputDecoration(labelText: 'Token字段名', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _recordUserIdFieldController, decoration: const InputDecoration(labelText: '用户编号字段', border: OutlineInputBorder()))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _recordBarcodeFieldController, decoration: const InputDecoration(labelText: '条码值字段', border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _recordTypeFieldController, decoration: const InputDecoration(labelText: '操作类型字段', border: OutlineInputBorder()))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _recordInValueController, decoration: const InputDecoration(labelText: '入库值', border: OutlineInputBorder()))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _recordOutValueController, decoration: const InputDecoration(labelText: '出库值', border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _recordDeviceIdFieldController, decoration: const InputDecoration(labelText: '设备编号字段', border: OutlineInputBorder()))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _recordDeviceNameFieldController, decoration: const InputDecoration(labelText: '设备名称字段', border: OutlineInputBorder()))),
                      ],
                    ),
                    ElevatedButton(onPressed: _testRecord, child: const Text('测试提交记录')),
                    if (_recordResult != null) _buildResult(_recordResult!),
                  ]),
                  
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _saveConfig,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('保存配置'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildResult(Map<String, dynamic> result) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
      child: SelectableText(
        const JsonEncoder.withIndent('  ').convert(result),
        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
      ),
    );
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    _loginPathController.dispose();
    _loginUsernameFieldController.dispose();
    _loginPasswordFieldController.dispose();
    _loginTokenPathController.dispose();
    _loginUserIdPathController.dispose();
    _barcodePathController.dispose();
    _barcodeTokenFieldController.dispose();
    _recordPathController.dispose();
    _recordTokenFieldController.dispose();
    _recordUserIdFieldController.dispose();
    _recordBarcodeFieldController.dispose();
    _recordTypeFieldController.dispose();
    _recordInValueController.dispose();
    _recordOutValueController.dispose();
    _recordDeviceIdFieldController.dispose();
    _recordDeviceNameFieldController.dispose();
    super.dispose();
  }
}