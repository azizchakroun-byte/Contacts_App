import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

static const String baseUrl = 'http://localhost:8000';

  static String? _accessToken;

  static String? get accessToken => _accessToken;

  static void setToken(String? token) {
    _accessToken = token;
  }

  static void clearToken() {
    _accessToken = null;
  }

  static Map<String, String> _authHeaders({bool jsonBody = true}) {
    final headers = <String, String>{};
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (_accessToken != null && _accessToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  static Future<bool> signup(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _accessToken = data['access_token'] as String?;
      return _accessToken != null;
    }
    return false;
  }

  static Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': email, 'password': password},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _accessToken = data['access_token'] as String?;
      return _accessToken != null;
    }
    return false;
  }

  static Future<List<Map<String, dynamic>>> fetchContacts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/contacts'),
      headers: _authHeaders(jsonBody: false),
    );
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load contacts (${response.statusCode})');
  }

  static Future<Map<String, dynamic>> createContact({
    required String name,
    required String phone,
    String? email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/contacts'),
      headers: _authHeaders(),
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
      }),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to create contact (${response.statusCode})');
  }

  static Future<Map<String, dynamic>> updateContact({
    required int id,
    required String name,
    required String phone,
    String? email,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/contacts/$id'),
      headers: _authHeaders(),
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to update contact (${response.statusCode})');
  }

  static Future<void> deleteContact(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/contacts/$id'),
      headers: _authHeaders(jsonBody: false),
    );
    if (response.statusCode != 204) {
      throw Exception('Failed to delete contact (${response.statusCode})');
    }
  }
}
