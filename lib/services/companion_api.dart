import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CompanionApi {
  CompanionApi._();
  static final CompanionApi instance = CompanionApi._();

  String? token;
  bool requiresPin = false;
  bool needsAuth = false;

  final _stateController = StreamController<void>.broadcast();
  Stream<void> get onAuthChanged => _stateController.stream;

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> getJson(String path) async {
    final res = await http.get(Uri.parse(path), headers: headers);
    if (res.statusCode == 401) {
      needsAuth = true;
      token = null;
      _stateController.add(null);
      throw Exception('PIN required');
    }
    final data = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw Exception(
          (data is Map ? data['error'] : null) ?? 'HTTP ${res.statusCode}');
    }
    return data is Map<String, dynamic> ? data : {};
  }

  Future<Map<String, dynamic>> postJson(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final res = await http.post(
      Uri.parse(path),
      headers: headers,
      body: jsonEncode(body ?? const {}),
    );
    if (res.statusCode == 401) {
      needsAuth = true;
      token = null;
      _stateController.add(null);
      throw Exception('PIN required');
    }
    final data = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw Exception(
          (data is Map ? data['error'] : null) ?? 'HTTP ${res.statusCode}');
    }
    return data is Map<String, dynamic> ? data : {};
  }

  Future<void> checkInfo() async {
    try {
      final info = await getJson('/api/v1/info');
      requiresPin = info['requires_pin'] == true;
      needsAuth = requiresPin && (token == null || token!.isEmpty);
      _stateController.add(null);
    } catch (_) {}
  }

  Future<bool> pair(String pin) async {
    final res = await postJson('/api/v1/pair', {
      'pin': pin.trim(),
      'client_name': 'YAAS Companion Web',
    });
    token = res['token']?.toString();
    needsAuth = false;
    _stateController.add(null);
    return true;
  }
}
