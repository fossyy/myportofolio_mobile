import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

const validToken = 'test-token';

class FakeBackend {
  FakeBackend({
    List<Map<String, dynamic>>? projects,
    List<Map<String, dynamic>>? education,
    List<Map<String, dynamic>>? experiences,
  }) : projects = projects ?? [sampleProject()],
       education = education ?? [sampleEducation()],
       experiences = experiences ?? [sampleExperience()];

  final List<Map<String, dynamic>> projects;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experiences;
  final List<http.Request> requests = [];
  int? forcedStatus;
  int _nextId = 100;

  static Map<String, dynamic> sampleProject() => {
    'id': 1,
    'title': 'Portfolio API',
    'description': 'Django REST Framework backend for portfolio.',
    'source_url': 'https://github.com/fossyy/myportofolio',
    'live_url': 'https://bagas-aulia-myportofolio.pws.cs.ui.ac.id',
    'star_count': 3,
    'is_starred': false,
    'starred_by_names': 'alice, bob',
  };

  static Map<String, dynamic> sampleEducation() => {
    'id': 1,
    'qualification': 'S1 Ilmu Komputer',
    'institution': 'Universitas Indonesia',
    'start_year': 2025,
    'end_year': null,
    'period': '2025 - Present',
    'star_count': 2,
    'is_starred': false,
    'starred_by_names': 'alice, bob',
  };

  static Map<String, dynamic> sampleExperience() => {
    'id': '7f0c6a3e-1111-4c1a-9a6e-2b7d8f9e0a11',
    'title': 'Software Engineer Intern',
    'organization': 'Fasilkom UI',
    'description': 'Membangun aplikasi Flutter.',
    'project': 'MyPortfolio',
    'technologies': 'Flutter, Django',
    'category': 'internship',
    'category_display': 'Internship',
    'thumbnail': null,
    'started_at': '2026-01-10',
    'ended_at': null,
    'period': 'Jan 2026 - Present',
    'is_ongoing': true,
    'star_count': 1,
    'is_starred': true,
    'starred_by_names': 'alice',
  };

  ApiClient get apiClient =>
      ApiClient(client: MockClient(_handle), baseUrl: 'http://localhost:8000');

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path;
    final method = request.method;

    if (path == '/api/v1/auth/token/' && method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['username'] == 'owner' && body['password'] == 'secret') {
        return _json({'token': validToken}, 200);
      }
      return _json({
        'non_field_errors': ['Unable to log in.'],
      }, 400);
    }
    if (path == '/api/v1/auth/logout/' && method == 'POST') {
      return http.Response('', 204);
    }

    final status = forcedStatus;
    if (status != null) {
      return _json({'detail': 'Forced error.'}, status);
    }

    final collections = {
      'projects': projects,
      'education': education,
      'experiences': experiences,
    };
    final segments = request.url.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (segments.length < 3 || segments[0] != 'api' || segments[1] != 'v1') {
      return http.Response('Not Found', 404);
    }
    final items = collections[segments[2]];
    if (items == null) return http.Response('Not Found', 404);

    if (segments.length == 3 && method == 'GET') {
      return _json(items, 200);
    }
    if (request.headers['Authorization'] != 'Token $validToken') {
      return _json({'detail': 'Invalid token.'}, 401);
    }
    if (segments.length == 3 && method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final id = segments[2] == 'experiences' ? 'new-${_nextId++}' : _nextId++;
      final created = {...body, 'id': id, 'star_count': 0};
      items.add(created);
      return _json(created, 201);
    }
    if (segments.length == 4) {
      final index = items.indexWhere((item) => '${item['id']}' == segments[3]);
      if (index == -1) return http.Response('Not Found', 404);
      if (method == 'PATCH') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        items[index] = {...items[index], ...body};
        return _json(items[index], 200);
      }
      if (method == 'DELETE') {
        items.removeAt(index);
        return http.Response('', 204);
      }
    }
    return http.Response('Method Not Allowed', 405);
  }

  http.Response _json(Object body, int status) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}

Future<void> pumpScreen(
  WidgetTester tester,
  Widget home, {
  FakeBackend? backend,
  String? token = validToken,
  Size size = const Size(360, 720),
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final apiClient = (backend ?? FakeBackend()).apiClient;
  return tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: apiClient),
        ChangeNotifierProvider(
          create: (_) => AuthState(apiClient, initialToken: token),
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: home,
      ),
    ),
  );
}
