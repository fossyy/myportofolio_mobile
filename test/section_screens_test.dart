import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';

import 'helpers/fake_backend.dart';

void main() {
  group('EducationListScreen', () {
    testWidgets('menampilkan loading lalu daftar tanpa login', (tester) async {
      await pumpScreen(tester, const EducationListScreen(), token: null);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();

      expect(find.text('S1 Ilmu Komputer'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('menampilkan kondisi kosong', (tester) async {
      await pumpScreen(
        tester,
        const EducationListScreen(),
        backend: FakeBackend(education: []),
      );
      await tester.pumpAndSettle();

      expect(find.text('No education found.'), findsOneWidget);
    });

    testWidgets('menampilkan error lalu Retry memuat ulang', (tester) async {
      final backend = FakeBackend()..forcedStatus = 500;
      await pumpScreen(tester, const EducationListScreen(), backend: backend);
      await tester.pumpAndSettle();

      expect(find.textContaining('Failed to load education'), findsOneWidget);

      backend.forcedStatus = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('S1 Ilmu Komputer'), findsOneWidget);
    });

    testWidgets('membuka detail berisi seluruh field', (tester) async {
      await pumpScreen(tester, const EducationListScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('S1 Ilmu Komputer'));
      await tester.pumpAndSettle();

      expect(find.byType(EducationDetailScreen), findsOneWidget);
      for (final text in [
        'Universitas Indonesia',
        '2025',
        'Present',
        'Masih berlangsung',
        'alice, bob',
      ]) {
        expect(find.text(text), findsWidgets);
      }
    });

    testWidgets('tombol tambah meminta login saat belum login', (tester) async {
      await pumpScreen(tester, const EducationListScreen(), token: null);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Tambah Edukasi'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('entri baru langsung muncul setelah disimpan', (tester) async {
      await pumpScreen(
        tester,
        const EducationListScreen(),
        backend: FakeBackend(education: []),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Tambah Edukasi'));
      await tester.pumpAndSettle();
      expect(find.byType(EducationFormPage), findsOneWidget);

      Finder field(String label) => find.widgetWithText(TextFormField, label);
      await tester.enterText(field('Kualifikasi'), 'SMA IPA');
      await tester.enterText(field('Institusi'), 'SMAN 1');
      await tester.enterText(field('Tahun Mulai'), '2022');
      await tester.enterText(field('Tahun Selesai'), '2025');
      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.byType(EducationListScreen), findsOneWidget);
      expect(find.text('SMA IPA'), findsOneWidget);
    });

    testWidgets('hapus dari detail lalu daftar diperbarui', (tester) async {
      final backend = FakeBackend();
      await pumpScreen(tester, const EducationListScreen(), backend: backend);
      await tester.pumpAndSettle();

      await tester.tap(find.text('S1 Ilmu Komputer'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus edukasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(backend.education, isEmpty);
      expect(find.byType(EducationListScreen), findsOneWidget);
      expect(find.text('No education found.'), findsOneWidget);
    });

    testWidgets('hapus dengan token kedaluwarsa meminta login', (tester) async {
      final backend = FakeBackend();
      await pumpScreen(
        tester,
        EducationDetailScreen(
          education: Education.fromJson(FakeBackend.sampleEducation()),
        ),
        backend: backend,
        token: 'expired',
      );
      await tester.tap(find.byTooltip('Hapus edukasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(backend.education, hasLength(1));
    });
  });

  group('ExperienceListScreen', () {
    testWidgets('menampilkan daftar dan detail tanpa login', (tester) async {
      await pumpScreen(tester, const ExperienceListScreen(), token: null);
      await tester.pumpAndSettle();

      expect(find.text('Software Engineer Intern'), findsOneWidget);

      await tester.tap(find.text('Software Engineer Intern'));
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceDetailScreen), findsOneWidget);
      for (final text in [
        'Fasilkom UI',
        'Internship',
        'Membangun aplikasi Flutter.',
        'MyPortfolio',
        'Flutter, Django',
        '10 Jan 2026',
        'Ya',
      ]) {
        expect(find.text(text), findsWidgets);
      }
    });

    testWidgets('menampilkan kondisi kosong dan error', (tester) async {
      final backend = FakeBackend(experiences: []);
      await pumpScreen(tester, const ExperienceListScreen(), backend: backend);
      await tester.pumpAndSettle();
      expect(find.text('No experiences found.'), findsOneWidget);

      backend.forcedStatus = 503;
      await tester.drag(
        find.text('No experiences found.'),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Failed to load experiences'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
