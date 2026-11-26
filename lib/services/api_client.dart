import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const Map<String, String> _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _authHeaders(String token) => {
    ..._jsonHeaders,
    'Authorization': 'Token $token',
  };

  Future<List<Project>> getProjects() async {
    final response = await _client.get(
      _uri('/api/v1/projects/'),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/projects/'),
      headers: _authHeaders(token),
      body: jsonEncode(project.toJson()),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Project.fromJson(decoded);
  }

  Future<List<Education>> getEducation() async {
    final decoded = await _getList('/api/v1/education/');
    return decoded.map(Education.fromJson).toList();
  }

  Future<Education> createEducation(
    Education education, {
    required String token,
  }) async {
    final decoded = await _send(
      'POST',
      '/api/v1/education/',
      token: token,
      body: education.toJson(),
    );
    return Education.fromJson(decoded);
  }

  Future<Education> updateEducation(
    int id,
    Education education, {
    required String token,
  }) async {
    final decoded = await _send(
      'PATCH',
      '/api/v1/education/$id/',
      token: token,
      body: education.toJson(),
    );
    return Education.fromJson(decoded);
  }

  Future<void> deleteEducation(int id, {required String token}) async {
    final response = await _client.delete(
      _uri('/api/v1/education/$id/'),
      headers: _authHeaders(token),
    );
    _ensureSuccess(response);
  }

  Future<List<Experience>> getExperiences() async {
    final decoded = await _getList('/api/v1/experiences/');
    return decoded.map(Experience.fromJson).toList();
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final decoded = await _send(
      'POST',
      '/api/v1/experiences/',
      token: token,
      body: experience.toJson(),
    );
    return Experience.fromJson(decoded);
  }

  Future<Experience> updateExperience(
    String id,
    Experience experience, {
    required String token,
  }) async {
    final decoded = await _send(
      'PATCH',
      '/api/v1/experiences/$id/',
      token: token,
      body: experience.toJson(),
    );
    return Experience.fromJson(decoded);
  }

  Future<void> deleteExperience(String id, {required String token}) async {
    final response = await _client.delete(
      _uri('/api/v1/experiences/$id/'),
      headers: _authHeaders(token),
    );
    _ensureSuccess(response);
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: _jsonHeaders,
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['token'] as String;
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: {'Accept': 'application/json', 'Authorization': 'Token $token'},
    );
    _ensureSuccess(response);
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final response = await _client.get(
      _uri(path),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final request = http.Request(method, _uri(path))
      ..headers.addAll(_authHeaders(token))
      ..body = jsonEncode(body);
    final response = await http.Response.fromStream(
      await _client.send(request),
    );
    _ensureSuccess(response);
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}
