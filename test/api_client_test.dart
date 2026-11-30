import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

import 'helpers/fake_backend.dart';

void main() {
  late FakeBackend backend;
  late ApiClient api;

  setUp(() {
    backend = FakeBackend();
    api = backend.apiClient;
  });

  group('education', () {
    test('GET bersifat publik dan mem-parsing field snake_case', () async {
      final entries = await api.getEducation();

      final request = backend.requests.single;
      expect(request.method, 'GET');
      expect(request.url.toString(), 'http://localhost:8000/api/v1/education/');
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(entries.single.qualification, 'S1 Ilmu Komputer');
      expect(entries.single.startYear, 2025);
      expect(entries.single.endYear, isNull);
      expect(entries.single.starCount, 2);
    });

    test('POST mengirim token dan tidak mengirim field read-only', () async {
      final created = await api.createEducation(
        const Education(
          id: 99,
          qualification: 'SMA IPA',
          institution: 'SMAN 1',
          startYear: 2022,
          endYear: 2025,
          starCount: 5,
        ),
        token: validToken,
      );

      final request = backend.requests.single;
      expect(request.method, 'POST');
      expect(request.headers['Authorization'], 'Token $validToken');
      expect(jsonDecode(request.body), {
        'qualification': 'SMA IPA',
        'institution': 'SMAN 1',
        'start_year': 2022,
        'end_year': 2025,
      });
      expect(created.id, isNot(99));
      expect(created.starCount, 0);
    });

    test('PATCH dan DELETE memakai URL detail', () async {
      await api.updateEducation(
        1,
        const Education(
          qualification: 'S1 Ilmu Komputer',
          institution: 'Fasilkom UI',
          startYear: 2025,
        ),
        token: validToken,
      );
      await api.deleteEducation(1, token: validToken);

      expect(backend.requests.map((r) => '${r.method} ${r.url.path}'), [
        'PATCH /api/v1/education/1/',
        'DELETE /api/v1/education/1/',
      ]);
      expect(backend.education, isEmpty);
    });

    test('token tidak valid melempar ApiException 401', () async {
      expect(
        () => api.createEducation(
          const Education(
            qualification: 'A',
            institution: 'B',
            startYear: 2020,
          ),
          token: 'expired',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });

  group('experience', () {
    test('GET mem-parsing UUID, tanggal, dan thumbnail null', () async {
      final experiences = await api.getExperiences();

      final experience = experiences.single;
      expect(experience.id, FakeBackend.sampleExperience()['id']);
      expect(experience.startedAt, DateTime(2026, 1, 10));
      expect(experience.endedAt, isNull);
      expect(experience.thumbnail, isEmpty);
      expect(experience.categoryLabel, 'Internship');
      expect(experience.isStarred, isTrue);
    });

    test('POST mengirim tanggal format YYYY-MM-DD', () async {
      await api.createExperience(
        Experience(
          title: 'Asisten Dosen',
          organization: 'Fasilkom UI',
          description: 'Membantu praktikum PBP.',
          startedAt: DateTime(2026, 8, 5),
          endedAt: DateTime(2026, 12, 20),
        ),
        token: validToken,
      );

      final body = jsonDecode(backend.requests.single.body) as Map;
      expect(body['started_at'], '2026-08-05');
      expect(body['ended_at'], '2026-12-20');
      expect(body['category'], 'full-time');
      expect(body.keys, isNot(contains('id')));
      expect(body.keys, isNot(contains('star_count')));
    });

    test('DELETE memakai id UUID', () async {
      final id = FakeBackend.sampleExperience()['id'] as String;
      await api.deleteExperience(id, token: validToken);

      expect(backend.requests.single.url.path, '/api/v1/experiences/$id/');
      expect(backend.experiences, isEmpty);
    });
  });

  test('respons non-2xx pada GET melempar ApiException', () async {
    final failing = ApiClient(
      client: MockClient((_) async => http.Response('boom', 500)),
      baseUrl: 'http://localhost:8000',
    );

    expect(
      failing.getEducation,
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
      ),
    );
  });
}
