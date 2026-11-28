import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';

import 'helpers/fake_backend.dart';

Future<void> pumpForm(
  WidgetTester tester, {
  Size size = const Size(360, 720),
  FakeBackend? backend,
  String? token = validToken,
  Widget form = const ExperienceFormPage(),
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

Future<void> pickDay(WidgetTester tester, String label, String day) async {
  await tapVisible(tester, field(label));
  await tester.tap(find.text(day));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> fillRequired(WidgetTester tester) async {
  await tester.enterText(field('Judul / Posisi'), 'Software Engineer Intern');
  await tester.enterText(field('Organisasi'), 'Fasilkom UI');
  await tester.enterText(field('Deskripsi'), 'Membangun aplikasi Flutter.');
}

void main() {
  testWidgets('memakai Scaffold, AppBar bertema, drawer, dan tombol Simpan', (
    tester,
  ) async {
    await pumpForm(tester);

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    final context = tester.element(find.byType(ExperienceFormPage));
    expect(appBar.backgroundColor, Theme.of(context).colorScheme.primary);
    expect(find.text('Add Experience Form'), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.byType(Form), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('menolak isian wajib yang kosong atau hanya spasi', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(field('Judul / Posisi'), '   ');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('Judul tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Organisasi tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Deskripsi tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Tanggal mulai wajib dipilih!'), findsOneWidget);
    expect(
      find.text('Pilih tanggal selesai atau aktifkan "Masih berlangsung"!'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('memeriksa batas panjang dan format URL', (tester) async {
    await pumpForm(tester);

    await tester.enterText(field('Judul / Posisi'), 'a' * 256);
    await tester.enterText(field('Proyek (opsional)'), 'p' * 256);
    await tester.enterText(field('URL Thumbnail (opsional)'), 'bukan-url');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('Judul maksimal 255 karakter!'), findsOneWidget);
    expect(find.text('Proyek maksimal 255 karakter!'), findsOneWidget);
    expect(
      find.text(
        'URL thumbnail harus berupa URL http:// atau https:// yang valid!',
      ),
      findsOneWidget,
    );

    await tester.enterText(
      field('URL Thumbnail (opsional)'),
      'ftp://example.com/a.png',
    );
    await tapVisible(tester, find.text('Simpan'));
    expect(
      find.text(
        'URL thumbnail harus berupa URL http:// atau https:// yang valid!',
      ),
      findsOneWidget,
    );
  });

  testWidgets('menolak tanggal selesai sebelum tanggal mulai', (tester) async {
    await pumpForm(tester);
    await fillRequired(tester);

    await pickDay(tester, 'Tanggal Mulai', '20');
    await pickDay(tester, 'Tanggal Selesai', '10');
    await tapVisible(tester, find.text('Simpan'));

    expect(
      find.text('Tanggal selesai tidak boleh sebelum tanggal mulai!'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('menampilkan ringkasan lalu mengosongkan form setelah OK', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillRequired(tester);

    await tapVisible(tester, find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.text('Internship').last);
    await tester.pumpAndSettle();

    await tester.enterText(field('Proyek (opsional)'), 'MyPortfolio');
    await tester.enterText(field('Teknologi (opsional)'), 'Flutter, , Django ');
    await tester.enterText(
      field('URL Thumbnail (opsional)'),
      'https://example.com/thumb.png',
    );
    await pickDay(tester, 'Tanggal Mulai', '10');
    await tapVisible(tester, find.text('Masih berlangsung'));

    final endField = tester.widget<TextFormField>(field('Tanggal Selesai'));
    expect(endField.enabled, isFalse);

    await tapVisible(tester, find.text('Simpan'));

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(find.text('Pengalaman berhasil disimpan!'), findsOneWidget);
    for (final text in [
      'Software Engineer Intern',
      'Fasilkom UI',
      'Internship',
      'Membangun aplikasi Flutter.',
      'MyPortfolio',
      'Flutter, Django',
      'https://example.com/thumb.png',
    ]) {
      expect(
        find.descendant(of: dialog, matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: dialog, matching: find.textContaining('— Present')),
      findsOneWidget,
    );

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(ExperienceFormPage), findsOneWidget);
    final title = tester.widget<TextFormField>(field('Judul / Posisi'));
    expect(title.controller!.text, isEmpty);
    expect(find.text('Full-Time'), findsOneWidget);
  });

  testWidgets('tombol Simpan tetap terjangkau di layar sempit', (tester) async {
    await pumpForm(tester, size: const Size(320, 480));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan').hitTestable(), findsOneWidget);
  });

  testWidgets('mengirim POST dengan tanggal format YYYY-MM-DD', (tester) async {
    final backend = FakeBackend(experiences: []);
    await pumpForm(tester, backend: backend);
    await fillRequired(tester);
    await pickDay(tester, 'Tanggal Mulai', '10');
    await tapVisible(tester, find.text('Masih berlangsung'));
    await tapVisible(tester, find.text('Simpan'));

    final post = backend.requests.singleWhere((r) => r.method == 'POST');
    expect(post.url.path, '/api/v1/experiences/');
    expect(post.headers['Authorization'], 'Token $validToken');
    final body = jsonDecode(post.body) as Map<String, dynamic>;
    expect(body.containsKey('id'), isFalse);
    expect(body.containsKey('star_count'), isFalse);
    expect(body['title'], 'Software Engineer Intern');
    expect(body['category'], 'full-time');
    expect(body['started_at'], matches(RegExp(r'^\d{4}-\d{2}-10$')));
    expect(body['ended_at'], isNull);
    expect(backend.experiences, hasLength(1));
  });

  testWidgets('meminta login sebelum menyimpan jika belum login', (
    tester,
  ) async {
    final backend = FakeBackend(experiences: []);
    await pumpForm(tester, backend: backend, token: null);
    await fillRequired(tester);
    await pickDay(tester, 'Tanggal Mulai', '10');
    await tapVisible(tester, find.text('Masih berlangsung'));
    await tapVisible(tester, find.text('Simpan'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(backend.requests.where((r) => r.method == 'POST'), isEmpty);
  });

  testWidgets('status 401 menghapus sesi dan membuka halaman login', (
    tester,
  ) async {
    final backend = FakeBackend(experiences: [])..forcedStatus = 401;
    await pumpForm(tester, backend: backend);
    await fillRequired(tester);
    await pickDay(tester, 'Tanggal Mulai', '10');
    await tapVisible(tester, find.text('Masih berlangsung'));
    await tapVisible(tester, find.text('Simpan'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sesi berakhir. Silakan login kembali.'), findsOneWidget);
  });

  testWidgets('mode edit mengisi form dan mengirim PATCH', (tester) async {
    final backend = FakeBackend();
    await pumpForm(
      tester,
      backend: backend,
      form: ExperienceFormPage(
        initial: Experience.fromJson(FakeBackend.sampleExperience()),
      ),
    );

    expect(find.text('Edit Experience Form'), findsOneWidget);
    expect(find.text('Internship'), findsOneWidget);
    expect(find.text('10 Jan 2026'), findsOneWidget);

    await tester.enterText(field('Organisasi'), 'Ristek');
    await tapVisible(tester, find.text('Simpan'));

    final patch = backend.requests.singleWhere((r) => r.method == 'PATCH');
    expect(
      patch.url.path,
      '/api/v1/experiences/${FakeBackend.sampleExperience()['id']}/',
    );
    expect(jsonDecode(patch.body)['started_at'], '2026-01-10');
    expect(backend.experiences.single['organization'], 'Ristek');
  });
}
