import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  final String baseUrl;
  String? authToken;

  ApiClient({required this.baseUrl, this.authToken});

  factory ApiClient.fromEnv() {
    final raw = dotenv.env['API_BASE_URL'] ?? 'http://localhost:8002';
    final normalized = _normalizeBaseUrlForPlatform(raw);
    return ApiClient(baseUrl: normalized);
  }

  static String _normalizeBaseUrlForPlatform(String input) {
    // Ensure no trailing slash
    String url = input.endsWith('/') ? input.substring(0, input.length - 1) : input;
    // Map localhost to emulator loopback on Android
    if (Platform.isAndroid) {
      if (url.contains('localhost') || url.contains('127.0.0.1')) {
        url = url.replaceFirst('localhost', '10.0.2.2').replaceFirst('127.0.0.1', '10.0.2.2');
      }
    }
    return url;
  }

  // Auto-discovery: pick the first healthy base URL and cache it
  static Future<String> discoverBaseUrl({String? override}) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('api_base_url');
    if (override != null && override.isNotEmpty) {
      await prefs.setString('api_base_url', override);
      return override;
    }
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final envUrl = dotenv.env['API_BASE_URL'];
    final List<String> candidates = [];
    if (envUrl != null && envUrl.isNotEmpty) candidates.add(envUrl);
    if (Platform.isAndroid) {
      candidates.addAll([
        'http://10.0.2.2:8002', // Android emulator (AVD)
        'http://10.0.3.2:8002', // Genymotion
      ]);
    }
    candidates.addAll([
      'http://localhost:8002',
      'http://127.0.0.1:8002',
      'https://pravha-backend.railway.app',
    ]);

    for (final raw in candidates) {
      final url = _normalizeBaseUrlForPlatform(raw);
      try {
        final resp = await http
            .get(Uri.parse('$url/health'))
            .timeout(const Duration(seconds: 2));
        if (resp.statusCode == 200) {
          await prefs.setString('api_base_url', url);
          return url;
        }
      } catch (_) {}
    }
    // Fallback to normalized env or localhost if nothing responds
    final fallback = _normalizeBaseUrlForPlatform(envUrl ?? 'http://localhost:8002');
    await prefs.setString('api_base_url', fallback);
    return fallback;
  }

  Map<String, String> _headers({Map<String, String>? extra}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (authToken != null) headers['Authorization'] = 'Bearer $authToken';
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Future<http.Response> get(String path, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path');
    return http.get(uri, headers: _headers(extra: headers));
  }

  Future<http.Response> post(String path, {Object? body, Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path');
    return http.post(uri, headers: _headers(extra: headers), body: body is String ? body : jsonEncode(body));
  }

  // Endpoints based on web config
  static const authLogin = '/auth/login';
  static const authRegister = '/auth/register';
  static const alertsHistory = '/alerts/history';
  static const alertsStats = '/alerts/stats';
  static const alertsBroadcast = '/alerts/broadcast';
  static const sosCreate = '/sos';
  static const sheltersList = '/shelters';
}


