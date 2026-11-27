import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';

import 'helpers/fake_backend.dart';

Future<void> pumpForm(
  WidgetTester tester, {
  Size size = const Size(360, 720),
  FakeBackend? backend,
  String? token = validToken,
  Widget form = const EducationFormPage(),
}) {
  return pumpScreen(tester, form, backend: backend, token: token, size: size);
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('memakai Scaffold, AppBar bertema, drawer, dan tombol Simpan', (
    tester,
  ) async {
    await pumpForm(tester);

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    final context = tester.element(find.byType(EducationFormPage));
    expect(appBar.backgroundColor, Theme.of(context).colorScheme.primary);
    expect(find.text('Add Education Form'), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.byType(Form), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('menolak isian wajib yang kosong atau hanya spasi', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Kualifikasi'), '   ');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('Kualifikasi tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Institusi tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Tahun mulai tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Tahun selesai tidak boleh kosong!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('memeriksa batas panjang, rentang tahun, dan urutan tahun', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Kualifikasi'), 'a' * 256);
    await tester.enterText(field('Institusi'), 'Universitas Indonesia');
    await tester.enterText(field('Tahun Mulai'), '0999');
    await tester.enterText(field('Tahun Selesai'), '2029');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('Kualifikasi maksimal 255 karakter!'), findsOneWidget);
    expect(
      find.text('Tahun mulai harus berupa tahun antara 1000 dan 9999!'),
      findsOneWidget,
    );

    await tester.enterText(field('Kualifikasi'), 'S1 Ilmu Komputer');
    await tester.enterText(field('Tahun Mulai'), '2025');
    await tester.enterText(field('Tahun Selesai'), '2020');
    await tapVisible(tester, find.text('Simpan'));

    expect(
      find.text('Tahun selesai tidak boleh sebelum tahun mulai!'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('input tahun hanya menerima angka maksimal empat digit', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Tahun Mulai'), '20a25x9');
    await tester.pump();

    final startYear = tester.widget<TextFormField>(field('Tahun Mulai'));
    expect(startYear.controller!.text, '2025');
  });

  testWidgets('menampilkan ringkasan lalu mengosongkan form setelah OK', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Kualifikasi'), '  S1 Ilmu Komputer ');
    await tester.enterText(field('Institusi'), 'Universitas Indonesia');
    await tester.enterText(field('Tahun Mulai'), '2025');
    await tapVisible(tester, find.text('Masih berlangsung'));

    final endYear = tester.widget<TextFormField>(field('Tahun Selesai'));
    expect(endYear.enabled, isFalse);

    await tapVisible(tester, find.text('Simpan'));

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(find.text('Edukasi berhasil disimpan!'), findsOneWidget);
    for (final text in [
      'S1 Ilmu Komputer',
      'Universitas Indonesia',
      '2025 — Present',
    ]) {
      expect(
        find.descendant(of: dialog, matching: find.text(text)),
        findsOneWidget,
      );
    }

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(EducationFormPage), findsOneWidget);
    final qualification = tester.widget<TextFormField>(field('Kualifikasi'));
    expect(qualification.controller!.text, isEmpty);
    final endYearAfter = tester.widget<TextFormField>(field('Tahun Selesai'));
    expect(endYearAfter.enabled, isTrue);
  });

  testWidgets('menampilkan periode dengan tahun selesai', (tester) async {
    await pumpForm(tester);

    await tester.enterText(field('Kualifikasi'), 'SMA IPA');
    await tester.enterText(field('Institusi'), 'SMAN 1');
    await tester.enterText(field('Tahun Mulai'), '2022');
    await tester.enterText(field('Tahun Selesai'), '2025');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('2022 — 2025'), findsOneWidget);
  });

  testWidgets('tombol Simpan tetap terjangkau di layar sempit', (tester) async {
    await pumpForm(tester, size: const Size(320, 480));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan').hitTestable(), findsOneWidget);
  });

  testWidgets('mengirim POST terautentikasi ke API saat Simpan', (
    tester,
  ) async {
    final backend = FakeBackend(education: []);
    await pumpForm(tester, backend: backend);

    await tester.enterText(field('Kualifikasi'), 'S1 Ilmu Komputer');
    await tester.enterText(field('Institusi'), 'Universitas Indonesia');
    await tester.enterText(field('Tahun Mulai'), '2025');
    await tapVisible(tester, find.text('Masih berlangsung'));
    await tapVisible(tester, find.text('Simpan'));

    final post = backend.requests.singleWhere((r) => r.method == 'POST');
    expect(post.url.path, '/api/v1/education/');
    expect(post.headers['Authorization'], 'Token $validToken');
    expect(jsonDecode(post.body), {
      'qualification': 'S1 Ilmu Komputer',
      'institution': 'Universitas Indonesia',
      'start_year': 2025,
      'end_year': null,
    });
    expect(backend.education, hasLength(1));
  });

  testWidgets('meminta login sebelum menyimpan jika belum login', (
    tester,
  ) async {
    final backend = FakeBackend(education: []);
    await pumpForm(tester, backend: backend, token: null);

    await tester.enterText(field('Kualifikasi'), 'S1 Ilmu Komputer');
    await tester.enterText(field('Institusi'), 'Universitas Indonesia');
    await tester.enterText(field('Tahun Mulai'), '2020');
    await tester.enterText(field('Tahun Selesai'), '2024');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(backend.requests.where((r) => r.method == 'POST'), isEmpty);
  });

  testWidgets('status 401 menghapus sesi dan membuka halaman login', (
    tester,
  ) async {
    final backend = FakeBackend(education: [])..forcedStatus = 401;
    await pumpForm(tester, backend: backend);

    await tester.enterText(field('Kualifikasi'), 'S1 Ilmu Komputer');
    await tester.enterText(field('Institusi'), 'Universitas Indonesia');
    await tester.enterText(field('Tahun Mulai'), '2020');
    await tester.enterText(field('Tahun Selesai'), '2024');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sesi berakhir. Silakan login kembali.'), findsOneWidget);
    expect(backend.education, isEmpty);
  });

  testWidgets('status 403 menampilkan SnackBar izin', (tester) async {
    final backend = FakeBackend(education: [])..forcedStatus = 403;
    await pumpForm(tester, backend: backend);

    await tester.enterText(field('Kualifikasi'), 'S1 Ilmu Komputer');
    await tester.enterText(field('Institusi'), 'Universitas Indonesia');
    await tester.enterText(field('Tahun Mulai'), '2020');
    await tester.enterText(field('Tahun Selesai'), '2024');
    await tapVisible(tester, find.text('Simpan'));

    expect(
      find.text('Akunmu tidak memiliki izin untuk menyimpan edukasi.'),
      findsOneWidget,
    );
    expect(find.byType(EducationFormPage), findsOneWidget);
  });

  testWidgets('mode edit mengisi form dan mengirim PATCH', (tester) async {
    final backend = FakeBackend();
    await pumpForm(
      tester,
      backend: backend,
      form: EducationFormPage(
        initial: Education.fromJson(FakeBackend.sampleEducation()),
      ),
    );

    expect(find.text('Edit Education Form'), findsOneWidget);
    final qualification = tester.widget<TextFormField>(field('Kualifikasi'));
    expect(qualification.controller!.text, 'S1 Ilmu Komputer');

    await tester.enterText(field('Institusi'), 'Fasilkom UI');
    await tapVisible(tester, find.text('Simpan'));

    final patch = backend.requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.url.path, '/api/v1/education/1/');
    expect(backend.education.single['institution'], 'Fasilkom UI');
  });
}
