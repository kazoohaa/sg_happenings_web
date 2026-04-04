import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config/api_config.dart';

/// FastAPI / common JSON error bodies: `{ "detail": "..." }` or validation list.
String parseApiErrorMessage(String body, {int? statusCode}) {
  if (body.isEmpty) {
    return statusCode != null ? 'Request failed ($statusCode)' : 'Request failed';
  }
  try {
    final decoded = json.decode(body);
    if (decoded is Map) {
      final detail = decoded['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          return first['msg'].toString();
        }
      }
    }
  } catch (_) {}
  return body;
}

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Set on successful [login]; used for `reviewed_by` on admin actions.
  static String? currentUserId;
  static Map<String, dynamic>? currentUser;

  static Uri _buildUri(String endpoint) {
    final url = endpoint.startsWith('http') 
        ? endpoint 
        : '$baseUrl${endpoint.startsWith('/') ? endpoint : '/$endpoint'}';
    return Uri.parse(url);
  }

  static Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      final msg = parseApiErrorMessage(response.body, statusCode: response.statusCode);
      throw Exception(msg);
    }
  }

  // Health check endpoint
  static Future<Map<String, dynamic>> checkHealth() async {
    final response = await http.get(_buildUri('/health'));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      _buildUri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );
    final result = await _handleResponse(response);
    final u = result['user'];
    if (u is Map) {
      currentUser = Map<String, dynamic>.from(
        u.map((k, v) => MapEntry(k.toString(), v)),
      );
      currentUserId = (currentUser!['id'] ?? '').toString();
    }
    return result;
  }

  // Generic GET request
  static Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http.get(_buildUri(endpoint));
    return _handleResponse(response);
  }

  // Generic POST request
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      _buildUri(endpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http.delete(_buildUri(endpoint));
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      _buildUri(endpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      _buildUri(endpoint),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    return _handleResponse(response);
  }

  /// Upload one image or video to `/uploads/event-media`; returns `{ "url": "..." }`.
  static Future<Map<String, dynamic>> uploadEventMedia(List<int> bytes, String filename) async {
    final uri = _buildUri('/uploads/event-media');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
      ),
    );
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }
}



