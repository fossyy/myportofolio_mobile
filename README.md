[![CI](https://github.com/fossyy/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/fossyy/myportofolio_mobile/actions/workflows/main.yaml)

# MyPortfolio Mobile

Nama: Bagas Aulia Rezki
NPM: 2506656545
Kelas: PBP E

Aplikasi mobile portofolio pribadi yang dibuat dengan Flutter. Proyek ini melanjutkan pekerjaan myportofolio yang dari python kemaren :).

## Fitur

- Tiga kartu identitas untuk NPM, nama, dan kelas.
- Tujuh kartu aksi: Lihat Portofolio, Tambah Proyek, Lihat Pengalaman, Tambah Pengalaman, Lihat Edukasi, Tambah Edukasi, dan Logout. Setiap kartu punya warna berbeda.
- Drawer dengan opsi Home, Projects, Add Project, Experience, Add Experience, Education, Add Education, serta Login atau Logout sesuai status sesi.
- Terhubung ke backend Django REST Framework untuk tiga bagian portofolio: Project, Experience, dan Education.
- Daftar Project, Experience, dan Education bisa dilihat tanpa login. Setiap daftar memakai `FutureBuilder` dan `RefreshIndicator`, serta punya tampilan loading, error dengan tombol Retry, dan kosong.
- Halaman detail Experience dan Education menampilkan seluruh field dari serializer, termasuk periode, status, jumlah bintang, dan siapa saja yang memberi bintang.
- Menambah, mengubah, dan menghapus Experience atau Education memerlukan login. Token disimpan di `AuthState` dan dikirim lewat header `Authorization: Token <key>`.
- Respons 401 menghapus sesi lalu membuka halaman login lagi. Respons 403 menampilkan pesan bahwa akun tidak punya izin. Error lain ditampilkan lewat SnackBar beserta kode statusnya.
- Setelah entri baru disimpan dari halaman daftar, aplikasi kembali ke daftar dan memuat ulang data sehingga entri baru langsung muncul.
- Validasi isian wajib, isian yang hanya berisi spasi, batas panjang, format URL, rentang tahun, serta urutan tanggal dan tahun.
- Halaman Tentang yang bisa dibuka dari ikon info di AppBar.
- Layout bisa digulir, sehingga tombol Simpan tetap bisa dijangkau di layar sempit atau saat papan ketik tampil.

## Struktur Proyek

```text
lib/
  main.dart                       # bootstrap aplikasi, MultiProvider untuk ApiClient dan AuthState
  config.dart                     # API_BASE_URL dari --dart-define
  models/
    project.dart                  # model Project @JsonSerializable
    education.dart                # model Education @JsonSerializable
    experience.dart               # model Experience @JsonSerializable
    date_only_converter.dart      # konversi DateTime ke format YYYY-MM-DD untuk DateField DRF
  services/
    api_client.dart               # semua pemanggilan HTTP dan ApiException
    auth_state.dart               # token login dan logout (ChangeNotifier)
  screens/
    menu.dart                     # halaman utama, InfoCard, dan ItemHomepage
    about_page.dart               # halaman Tentang
    login_screen.dart             # formulir login token
    project_list_screen.dart      # daftar Project
    project_detail_screen.dart    # detail Project
    project_form.dart             # formulir Tambah Proyek
    experience_list_screen.dart   # daftar Experience
    experience_detail_screen.dart # detail, edit, dan hapus Experience
    experience_form.dart          # formulir tambah dan edit Experience
    education_list_screen.dart    # daftar Education
    education_detail_screen.dart  # detail, edit, dan hapus Education
    education_form.dart           # formulir tambah dan edit Education
  utils/
    validators.dart               # validator bersama
    date_format.dart              # format tanggal tanpa package tambahan
  widgets/
    auth_guard.dart               # ensureLoggedIn dan handleApiError
    detail_field.dart             # pasangan label dan nilai di halaman detail
    list_states.dart              # tampilan error dengan Retry dan tampilan kosong
    left_drawer.dart              # drawer navigasi
    project_card.dart             # ItemCard untuk kartu aksi
    summary_dialog.dart           # AlertDialog ringkasan isian formulir
test/
  helpers/fake_backend.dart       # backend palsu berbasis MockClient untuk semua test
  api_client_test.dart            # unit test ApiClient (GET, POST, PATCH, DELETE, 401, 500)
  section_screens_test.dart       # widget test daftar dan detail Experience serta Education
  experience_form_test.dart       # widget test formulir Experience
  education_form_test.dart        # widget test formulir Education
  widget_test.dart                # widget test halaman utama, Project, drawer, dan login
```

Berkas `*.g.dart` hasil `json_serializable` tidak masuk repositori. Berkas ini diabaikan di `.gitignore` dan dikecualikan dari analyzer di `analysis_options.yaml`, jadi harus dibuat ulang dengan `build_runner` setelah clone.

## Cara Menjalankan

Pastikan Flutter sudah terpasang. Proyek ini memakai Flutter 3.47.9 dan Dart 3.13.7.

### Backend

- Repositori backend Django: https://github.com/fossyy/myportofolio
- API yang sudah di-deploy: https://bagas-aulia-myportofolio.pws.cs.ui.ac.id/api/v1/

Endpoint yang dipakai aplikasi ini:

| Method | Endpoint | Akses |
| --- | --- | --- |
| `POST` | `/api/v1/auth/token/` | publik, menukar username dan password dengan token |
| `POST` | `/api/v1/auth/logout/` | token |
| `GET` | `/api/v1/projects/`, `/api/v1/experiences/`, `/api/v1/education/` | publik |
| `POST` | `/api/v1/experiences/`, `/api/v1/education/` | token superuser |
| `PATCH` | `/api/v1/experiences/<uuid>/`, `/api/v1/education/<id>/` | token superuser atau grup Editor |
| `DELETE` | `/api/v1/experiences/<uuid>/`, `/api/v1/education/<id>/` | token superuser |

Untuk menjalankan backend secara lokal:

```bash
git clone https://github.com/fossyy/myportofolio.git
cd myportofolio
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

Akun yang dipakai untuk login di aplikasi harus superuser agar bisa menambah dan menghapus entri. Akun biasa tetap bisa login, tetapi permintaan tulisnya akan ditolak dengan 403.

### Aplikasi Flutter

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Alamat backend diatur lewat `--dart-define=API_BASE_URL`. Nilai default-nya `http://10.0.2.2:8000`, yaitu alamat `localhost` komputer jika dilihat dari emulator Android.

```bash
# emulator Android ke Django lokal
flutter run

# Chrome ke Django lokal
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

# perangkat apa pun ke backend yang sudah di-deploy
flutter run --dart-define=API_BASE_URL=https://bagas-aulia-myportofolio.pws.cs.ui.ac.id
```

Untuk perangkat lain, salin ID dari keluaran `flutter devices`, lalu jalankan `flutter run -d <id-perangkat>`.

### APK dari CI

Setiap push ke `main` dan setiap pull request menjalankan workflow `.github/workflows/main.yaml`. Job `build_apk` membuat APK release yang mengarah ke `API_BASE_URL` dari repository variable, atau ke URL PWS jika variabel itu belum diatur. APK bisa diunduh dari artefak `app-release-apk` di halaman run GitHub Actions.

## Pemeriksaan Kode

```bash
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

### Pengujian Manual Tugas 9

1. Jalankan Django dengan `python manage.py runserver`, lalu jalankan aplikasi dengan `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000`.
2. Tanpa login, buka Lihat Edukasi dan Lihat Pengalaman. Daftar tampil, dan mengetuk item membuka halaman detail.
3. Tekan Tambah Edukasi atau tombol tambah di halaman daftar. Aplikasi membuka halaman login lebih dulu.
4. Login dengan akun superuser, isi formulir, lalu tekan Simpan. Entri muncul di daftar, dan setelah halaman web Django di-refresh, entri yang sama juga terlihat di sana.
5. Buka detail entri, ubah dengan tombol edit, lalu hapus dengan tombol hapus. Daftar ikut diperbarui.
6. Hapus token akun lewat Django Admin, lalu kirim formulir lagi. Aplikasi menampilkan "Sesi berakhir. Silakan login kembali." dan membuka halaman login.
7. Pilih Logout dari drawer. Opsi Login kembali muncul.

### Pengujian Manual Tugas 8

1. Jalankan `flutter run -d chrome`.
2. Buka Tambah Pengalaman dan Tambah Edukasi dari kartu aksi, lalu kembali dengan tombol kembali.
3. Buka kedua formulir dari drawer, lalu pilih Home untuk kembali ke halaman utama.
4. Kosongkan salah satu isian wajib atau isi dengan spasi, lalu tekan Simpan. Pesan kesalahan harus muncul di kolom terkait.
5. Lengkapi isian, tekan Simpan, dan pastikan dialog menampilkan data yang baru dimasukkan. Tekan OK untuk kembali ke formulir.
6. Ulangi dengan mode perangkat selebar ponsel di DevTools Chrome untuk memastikan tombol Simpan tetap bisa dijangkau.

## Dokumentasi Progres Mingguan

### Minggu 8: Tutorial 08 (11 November 2026)

- Membuat proyek Flutter `myportofolio_mobile` dan menyiapkan struktur awal (`443db23`).
- Memisahkan halaman menu dari `main.dart` ke `lib/menu.dart`.
- Mengubah `MyHomePage` menjadi `StatelessWidget`.
- Menambahkan `InfoCard` untuk identitas dan `ItemCard` untuk aksi, lengkap dengan SnackBar.

### Tugas 7: Basic Flutter (9 sampai 16 November 2026)

- Mengerjakan perubahan di branch `feat/assignment-7` dengan commit terpisah untuk data, warna, dan UI.
- Mengganti data contoh dengan data aseli (`3babb7f`).
- Menambahkan atribut `color` pada `ItemHomepage` dan memberi warna berbeda untuk setiap kartu aksi (`50f45c7`).
- Menambahkan layout yang bisa digulir, penyesuaian jumlah kolom, dan halaman Tentang (`7eeb140`).
- Menambahkan pengujian untuk identitas, SnackBar, warna kartu, halaman Tentang, dan layout layar sempit.
- Menulis dokumentasi proyek dan jawaban pertanyaan reflektif di README ini.

### Minggu 9: Tutorial 09 (18 November 2026)

- Memindahkan halaman ke `lib/screens/` dan widget ke `lib/widgets/` (`0095efe`).
- Menambahkan `LeftDrawer` dengan opsi Home dan Add Project.
- Membuat formulir Tambah Proyek dengan `Form`, `GlobalKey<FormState>`, validator, dan `AlertDialog`.
- Kartu Tambah Proyek membuka formulir dengan `Navigator.push()`.

### Tugas 8: Navigation, Layouts, Forms, and Input Elements (16 sampai 23 November 2026)

- Mengerjakan perubahan di branch `feat/assignment-8` dengan commit terpisah untuk setiap bagian.
- Memindahkan halaman Tentang ke `lib/screens/` (`ea9b8a9`).
- Menambahkan atribut `page` pada `ItemHomepage`, sehingga kartu tidak lagi memeriksa nama untuk membuka halaman (`90ae428`).
- Membuat formulir Tambah Pengalaman dengan date picker, dropdown kategori, validasi URL, dan validasi urutan tanggal (`a6da06d`).
- Membuat formulir Tambah Edukasi dengan input tahun, validasi rentang tahun, dan validasi urutan tahun (`7eb2df6`).
- Menambahkan opsi Add Experience dan Add Education di drawer (`7fd266d`).
- Menambahkan kartu Tambah Pengalaman dan Tambah Edukasi di halaman utama (`ff539a4`).
- Menambahkan pengujian widget untuk navigasi, validasi, dialog ringkasan, dan layar sempit.
- Menulis jawaban pertanyaan reflektif Tugas 8 di README ini.

### Minggu 10: Tutorial 10 (25 November 2026)

- Menambahkan `http`, `provider`, `json_annotation`, `json_serializable`, dan `build_runner` (`c5ca5ab`).
- Membuat `ApiClient`, `AuthState`, `ensureLoggedIn`, dan halaman login berbasis token.
- Membuat model `Project` dengan `@JsonSerializable`, halaman daftar dan detail Project, serta mengirim formulir Tambah Proyek ke API.
- Menambahkan workflow GitHub Actions `very_good_workflows` dan unggah artefak APK release.

### Tugas 9: Flutter Backend Integration, Authentication, and CI/CD (23 sampai 30 November 2026)

- Mengerjakan perubahan di branch `feat/assignment-9` dengan commit terpisah untuk setiap bagian.
- Mengubah model `Education` dan `Experience` menjadi `@JsonSerializable(fieldRename: FieldRename.snake)`, dengan `includeToJson: false` untuk `id` dan field hitungan server, serta `DateOnlyConverter` untuk `DateField` (`7ff85f2`).
- Menambahkan metode GET publik serta POST, PATCH, dan DELETE terautentikasi untuk Education dan Experience di `ApiClient` (`baa3530`).
- Memindahkan penanganan `ApiException` ke `handleApiError` dan tampilan error atau kosong ke `list_states.dart`, sehingga dipakai bersama oleh tiga bagian (`433e759`).
- Mengirim formulir Education dan Experience ke API dengan token, termasuk mode edit (`ebb76fd`, `8b752ee`).
- Membuat halaman daftar dan detail Education serta Experience, lengkap dengan edit dan hapus (`780d36d`, `a6cf752`).
- Menambahkan kartu aksi dan opsi drawer untuk kedua daftar, serta mewajibkan login untuk kartu dan opsi tambah (`dddf65f`, `4f41199`).
- Memperbaiki pull-to-refresh yang melempar ulang error yang sudah ditampilkan `FutureBuilder` (`e8d92f2`).
- Menambahkan unit test `ApiClient` dan widget test layar daftar, detail, dan formulir dengan `MockClient` (`7ea66b5`).
- Menambahkan URL cadangan untuk build APK di CI (`32dd700`).
- Menulis dokumentasi setup dan jawaban pertanyaan reflektif Tugas 9 di README ini.

## AI disclosure

Saya tidak menggunakan AI. Seluruh implementasi dan dokumentasi pada tugas ini dikerjakan secara mandiri.

## Tugas 7

1. **Widget tree dan hubungan induk-anak**

   Widget tree adalah susunan widget yang membentuk tampilan aplikasi. Setiap widget menyimpan konfigurasi, lalu metode `build` mengembalikan widget lain sebagai anaknya. Di proyek ini akarnya adalah `MaterialApp`, lalu `MyHomePage`, `Scaffold`, `AppBar`, dan isi body. Body berisi `SafeArea`, `SingleChildScrollView`, `Column`, deretan `InfoCard`, dan `GridView` berisi `ItemCard`.

   Hubungan induk-anak bekerja dengan cara containment, bukan inheritance. Induk memberi batas ruang (constraints) kepada anak, anak menentukan ukuran, lalu induk mengatur posisi anak. Data juga mengalir ke bawah lewat constructor, misalnya `MyHomePage` mengirim `title` dan `content` ke `InfoCard`, serta objek `ItemHomepage` ke `ItemCard`. Sebaliknya, anak bisa memanggil aksi ke atas lewat callback atau API seperti `ScaffoldMessenger.of(context)`.

   Flutter menyimpan widget tree sebagai deskripsi yang tidak berubah. Saat state berubah, Flutter membuat widget baru, membandingkannya dengan element tree, lalu memperbarui render object yang perlu berubah. Karena itu, widget sendiri bukan tempat menyimpan state yang berubah-ubah.

2. **Widget yang dipakai dan fungsinya**

   Saya membagi widget yang saya pakai langsung di kode menjadi widget halaman, layout, dan tampilan. Tabel berikut merangkum fungsinya.

   | Widget | Fungsi |
   | --- | --- |
   | `MyApp` | Widget akar proyek yang mengembalikan `MaterialApp` dan mengatur tema aplikasi. |
   | `MaterialApp` | Menyiapkan tema, navigasi, dan halaman awal aplikasi Material. |
   | `MyHomePage` | Halaman menu utama yang menyimpan data pemilik dan daftar aksi. |
   | `Scaffold` | Kerangka halaman dengan AppBar, body, dan tempat SnackBar. |
   | `AppBar` | Bilah atas dengan judul dan tombol menuju halaman Tentang. |
   | `AboutPage` | Halaman statis berisi informasi aplikasi dan pemilik. |
   | `SafeArea` | Menjauhkan konten dari notch, status bar, dan area sistem. |
   | `SingleChildScrollView` | Membuat isi halaman menu bisa digulir. |
   | `ListView` | Menampilkan daftar bagian pada halaman Tentang. |
   | `Column` | Menyusun anak secara vertikal. |
   | `Row` | Menyusun anak secara horizontal. |
   | `Expanded` | Mengisi sisa ruang pada Row atau Column. |
   | `IntrinsicHeight` | Menyamakan tinggi kartu identitas dalam satu Row. |
   | `LayoutBuilder` | Membaca lebar layar untuk memilih 2 atau 3 kolom. |
   | `Padding` | Memberi jarak di dalam widget. |
   | `SizedBox` | Memberi jarak tetap antar-widget. |
   | `Center` | Menempatkan anak di tengah. |
   | `GridView.builder` | Membuat grid tombol aksi dari daftar `items`. |
   | `Text` | Menampilkan teks. |
   | `Icon` | Menampilkan ikon pada kartu dan halaman Tentang. |
   | `IconButton` | Tombol ikon info di AppBar. |
   | `Card` | Wadah bergaya kartu untuk identitas dan bagian Tentang. |
   | `Material` | Memberi warna latar dan efek material pada `ItemCard`. |
   | `InkWell` | Menangani ketukan dan ripple pada kartu aksi. |
   | `InfoCard` | Widget buatan sendiri untuk satu pasangan label dan nilai. |
   | `ItemCard` | Widget buatan sendiri untuk satu aksi portofolio. |
   | `_InfoRow` | Baris label dan nilai pada halaman Tentang. |
   | `_FeatureRow` | Baris ikon dan teks fitur pada halaman Tentang. |
   | `SnackBar` | Pesan singkat setelah tombol aksi ditekan. |
   | `ScaffoldMessenger` | Mengatur antrean SnackBar. Diakses lewat `.of(context)`, bukan ditulis langsung di kode kita. |
   | `Navigator` | Mengelola tumpukan halaman. Dipakai lewat `.of(context)` untuk membuka `AboutPage`. |
   | `MaterialPageRoute` | Rute yang dipakai saat membuka halaman Tentang. Ini route, bukan widget tampilan. |
   | `Theme` | Widget inherited dari `MaterialApp` yang menyediakan warna dan tipografi. Diakses lewat `Theme.of(context)`. |
   | `ItemHomepage` | Model data, bukan widget. Menyimpan nama, ikon, dan warna untuk `ItemCard`. |

   Selain itu ada objek konfigurasi yang bukan widget, yaitu `ThemeData`, `ColorScheme`, `TextStyle`, `EdgeInsets`, `BorderRadius`, `Colors`, `Icons`, `FontWeight`, dan `TextAlign`. AppBar di `AboutPage` juga membuat tombol kembali secara otomatis.

3. **Fungsi MaterialApp**

   `MaterialApp` adalah widget akar yang menyiapkan aplikasi dengan gaya Material Design. Di proyek ini, `MyApp.build` mengembalikan `MaterialApp` yang mengatur `title`, `theme`, dan `home: MyHomePage()`. Dari widget ini, seluruh halaman mendapat `ThemeData` yang sama, navigator untuk berpindah halaman, `ScaffoldMessenger` untuk SnackBar, serta pengaturan locale dan arah teks.

   `MaterialApp` biasanya dipakai sebagai root karena aplikasi butuh satu tempat untuk konfigurasi global. Kalau tema, navigasi, dan pengaturan bahasa dipasang terpisah di banyak tempat, perilakunya mudah tidak konsisten. Dengan `MaterialApp`, `Theme.of(context)` dan `Navigator.of(context)` bisa dipanggil dari widget mana pun di bawahnya. `MaterialApp` sendiri tidak menggambar halaman. Ia membungkus `WidgetsApp` dan menyediakan konfigurasi Material untuk halaman di dalam `home`.

   `MaterialApp` tidak wajib dipakai kalau aplikasi memakai gaya Cupertino atau hanya `WidgetsApp`, tetapi untuk aplikasi dengan komponen Material, widget ini memberi default yang lengkap. Tanpa `MaterialApp`, saya harus menyusun sendiri `WidgetsApp`, tema, navigator, dan pengaturan bahasa.

4. **StatelessWidget dan StatefulWidget**

   `StatelessWidget` adalah widget yang konfigurasinya tidak berubah setelah dibuat. Semua data berasal dari constructor atau sumber di luar widget, dan `build` hanya menyusun tampilan dari data itu. Stateless bukan berarti tidak pernah dibangun ulang. Widget ini tetap bisa rebuild saat induk atau InheritedWidget berubah, tetapi ia tidak punya state internal yang bisa diubah lewat `setState`. Contoh di proyek ini adalah `MyHomePage`, `InfoCard`, `ItemCard`, dan `AboutPage`. `MyHomePage` tetap stateless karena NPM, nama, kelas, dan daftar menu tidak berubah selama halaman terbuka.

   `StatefulWidget` memiliki objek `State` yang bertahan antar-rebuild. State bisa diubah lewat `setState`, dan perubahan itu memicu `build` ulang. Widget ini punya siklus hidup seperti `initState`, `didUpdateWidget`, dan `dispose`, sehingga cocok untuk input form, data dari API, animasi, timer, atau kontrol scroll.

   Saya memilih `StatelessWidget` selama tampilan hanya bergantung pada data tetap atau data yang dikirim induk. Saya memilih `StatefulWidget` kalau widget harus menyimpan nilai yang berubah sendiri, misalnya isi form tambah proyek atau status loading. SnackBar tidak membuat `MyHomePage` perlu stateful karena antrean SnackBar dikelola oleh `ScaffoldMessenger`.

5. **BuildContext**

   `BuildContext` adalah pegangan ke posisi sebuah widget di widget tree. Secara teknis, context terhubung dengan elemen tempat widget itu dipasang. Lewat context, widget bisa mencari data dari ancestor, seperti tema, ukuran layar, navigator, atau scaffold messenger.

   Di metode `build(BuildContext context)`, context menunjukkan lokasi widget yang sedang dibangun. Contohnya, `Theme.of(context)` di `MyHomePage` mencari `Theme` terdekat dari `MaterialApp`. `ScaffoldMessenger.of(context)` di `ItemCard` mencari pengelola SnackBar di atasnya. `Navigator.of(context)` di AppBar dipakai untuk membuka `AboutPage`, dan `Theme.of(context)` di `AboutPage` mengambil warna yang sama.

   Context hanya valid selama widget masih terpasang. Saya tidak menyimpannya untuk dipakai nanti, terutama setelah `await`. Kalau perlu memakai context setelah operasi async, saya harus memastikan widget masih mounted, misalnya dengan `context.mounted` atau `mounted` pada `State`. Context juga mencari ke atas, bukan ke bawah, jadi anak bisa menemukan ancestor, tetapi induk tidak bisa mencari anak lewat context.

6. **Hot reload dan hot restart**

   Hot reload mengirim perubahan kode Dart ke aplikasi yang sedang berjalan dalam mode debug. Flutter membangun ulang widget tree dan mempertahankan state, posisi scroll, serta halaman yang sedang terbuka. Saya memakai hot reload untuk perubahan teks, warna, padding, atau susunan widget karena hasilnya langsung terlihat tanpa kehilangan state.

   Hot restart juga menjalankan ulang kode Dart, tetapi state dan riwayat navigasi direset. Aplikasi kembali ke halaman awal. Hot restart dipakai saat perubahan ada di `main()`, inisialisasi di `initState`, variabel global atau static, atau ketika hot reload meninggalkan state lama yang tidak sesuai. Full restart (berhenti lalu menjalankan ulang aplikasi) diperlukan saat perubahan menyentuh kode native, plugin, `pubspec.yaml` dan dependency, `AndroidManifest.xml`, `Info.plist`, atau konfigurasi build. Perubahan seperti itu tidak cukup ditangani oleh hot reload karena bagian native atau dependency belum ikut dimuat ulang.

   Di proyek ini, perubahan tampilan menu dan halaman Tentang cukup dengan hot reload. Kalau saya mengubah cara data awal dibuat atau menambah package baru, saya memakai hot restart atau menjalankan ulang `flutter run` agar kode dan dependency benar-benar dimuat dari awal. Hot reload dan hot restart hanya tersedia di mode debug. Build release harus dibuat ulang.

### Tugas 8
1. `Navigator` menyimpan halaman dalam bentuk tumpukan (stack). `Navigator.push()` menaruh route baru di atas tumpukan, jadi halaman lama tetap ada di bawahnya dan pengguna bisa kembali ke sana. `Navigator.pushReplacement()` juga membuka route baru, tetapi route yang sedang aktif dibuang dulu, sehingga tumpukan tidak bertambah dan tidak ada halaman lama untuk dituju saat menekan kembali. `Navigator.pop()` membuang route paling atas dan menampilkan route di bawahnya. Method ini juga dipakai untuk menutup dialog, misalnya tombol OK di dialog ringkasan.

   Kartu aksi membuka formulir dengan `Navigator.push()`. Di `ItemCard`, kalau `item.page` tidak null, kartu memanggil `Navigator.push(context, MaterialPageRoute(builder: (context) => page))`. Karena halaman utama masih ada di bawah formulir, tombol kembali bawaan perangkat (atau tombol back di browser) menjalankan `pop` dan membawa pengguna kembali ke halaman utama. AppBar formulir menampilkan ikon menu, bukan tombol kembali, karena halaman formulir memakai drawer.

   Opsi Home di `LeftDrawer` memanggil `Navigator.pushReplacement()` dengan `MyHomePage()`. Halaman formulir yang sedang terbuka diganti dengan halaman utama yang baru, jadi pengguna tiba di halaman utama tanpa menumpuk halaman formulir di belakangnya. Opsi Add Project, Add Experience, dan Add Education juga memakai `pushReplacement`, sehingga berpindah-pindah lewat drawer tidak membuat tumpukan route makin panjang. Cara ini juga yang saya pakai untuk menguji alur kembali di Chrome.

2. Setiap halaman memakai susunan yang sama: `Scaffold` sebagai kerangka, `AppBar` di atas, `drawer: const LeftDrawer()` di samping, dan isi halaman di `body`. `Scaffold` sudah menyediakan tempat untuk AppBar, drawer, body, dan SnackBar, jadi saya tidak perlu mengatur posisi bagian-bagian itu sendiri di setiap halaman. `AppBar` selalu menampilkan judul halaman dengan gaya yang sama. Kalau halaman punya drawer, AppBar otomatis menampilkan ikon menu untuk membukanya. Ikon ini didahulukan daripada tombol kembali, jadi halaman yang dibuka dengan `push` tetap bisa ditutup lewat tombol kembali bawaan perangkat atau browser. Karena semua halaman memakai widget `LeftDrawer` yang sama, daftar opsinya selalu sama. Saat saya menambah Add Experience dan Add Education, cukup mengubah satu berkas dan perubahannya langsung terlihat di semua halaman.

   Contoh warna tema yang dipakai di lebih dari satu halaman adalah `Theme.of(context).colorScheme.primary`. Warna ini berasal dari `ColorScheme.fromSeed(seedColor: Colors.indigo)` di `main.dart`. Warna yang sama dipakai untuk latar AppBar di halaman utama, halaman Tentang, formulir Tambah Pengalaman, dan formulir Tambah Edukasi, juga untuk header drawer dan tombol Simpan. Kalau warna seed di `main.dart` diganti, semua bagian itu ikut berubah tanpa mengubah setiap halaman.

3. Formulir saya susun dalam satu kolom: `SafeArea`, lalu `Form`, `SingleChildScrollView`, `Center`, `ConstrainedBox`, dan `Column`. Satu kolom paling mudah dibaca di layar ponsel karena pengguna cukup mengisi dari atas ke bawah, dan urutan isiannya mengikuti urutan field di model Django. `CrossAxisAlignment.stretch` membuat setiap input dan tombol Simpan selebar layar, sehingga mudah diketuk. `ConstrainedBox` dengan lebar maksimal 600 piksel menjaga formulir tidak terlalu lebar saat dibuka di Chrome desktop. Tombol Simpan ada di akhir isi yang bisa digulir, bukan di posisi tetap, supaya tidak menutupi input saat papan ketik tampil.

   Widget pengatur jarak seperti `SizedBox(height: 16.0)` di antara input dan `padding: EdgeInsets.all(16.0)` di `SingleChildScrollView` memberi ruang yang konsisten. Jarak ini membuat label, pesan kesalahan, dan batas tiap input tidak saling berdempetan, dan isi formulir tidak menempel ke tepi layar. `SingleChildScrollView` adalah widget penggulirnya. Saat layar pendek atau papan ketik tampil, `Scaffold` mengecilkan area body, dan tanpa penggulir `Column` akan overflow lalu tombol Simpan tidak bisa dijangkau. Dengan penggulir, pengguna tinggal menggulir ke bawah. `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` juga menutup papan ketik saat pengguna menggulir. Pengujian `tombol Simpan tetap terjangkau di layar sempit` memastikan tombol tetap bisa diketuk di layar 320×480.

4. `GlobalKey<FormState>` adalah kunci yang dipasang di widget `Form` dan menjadi pegangan ke state formulir tersebut. Lewat `_formKey.currentState`, tombol Simpan bisa memanggil method milik formulir seperti `validate()` dan `reset()` tanpa harus menyimpan referensi setiap input satu per satu. Validator adalah fungsi di setiap `TextFormField` atau `DropdownButtonFormField` yang menerima nilai isian, lalu mengembalikan `null` kalau valid atau teks pesan kesalahan kalau tidak valid. Validator yang dipakai bersama saya kumpulkan di `lib/utils/validators.dart`. `validate()` menjalankan semua validator di dalam `Form`, menampilkan pesan kesalahan di bawah kolom yang gagal, dan mengembalikan `true` hanya kalau semua isian valid. Saat tombol Simpan ditekan, `_submit()` memanggil `_formKey.currentState!.validate()`. Kalau hasilnya `false`, fungsi berhenti dan dialog tidak muncul. Kalau `true`, data dibaca dari controller, dibuat menjadi objek `Experience` atau `Education`, lalu ditampilkan di `AlertDialog` lewat `showDialog()`.

   Contoh nilai yang ditolak adalah tahun mulai `0999` di formulir Tambah Edukasi. Input tahun memakai `TextInputType.number`, `FilteringTextInputFormatter.digitsOnly`, dan `maxLength: 4`, tetapi `0999` tetap terdiri dari empat angka sehingga lolos dari semua pembatas itu. Validator menolaknya dengan pesan "Tahun mulai harus berupa tahun antara 1000 dan 9999!" karena model `Education` memakai `MinValueValidator(1000)`. Contoh lain adalah tahun selesai `2020` dengan tahun mulai `2025`, atau URL thumbnail `bukan-url` walaupun papan ketiknya sudah `TextInputType.url`. Jenis input dan papan ketik hanya mengatur tombol apa yang muncul. Di Chrome atau saat pengguna menempel teks, aturan itu bisa dilewati, dan papan ketik tidak bisa mengecek aturan model seperti rentang angka, format URL, isian yang hanya berisi spasi, batas 255 karakter, atau urutan tanggal yang bergantung pada isian lain. Karena itu, validator tetap diperlukan sebagai pemeriksaan terakhir sebelum data dianggap sah.

### Assignment 9
1. `@JsonSerializable(fieldRename: FieldRename.snake)` membuat `build_runner` menghasilkan `fromJson` dan `toJson` yang otomatis memetakan field Dart bergaya camelCase ke nama field serializer DRF bergaya snake_case, misalnya `startYear` ke `start_year` dan `startedAt` ke `started_at`. Kalau widget mengirim `Map<String, dynamic>` mentah, setiap nama key adalah string biasa yang tidak diperiksa compiler. Salah ketik seperti `'startYear'` atau `'start_yaer'` baru ketahuan saat server mengembalikan 400, atau lebih buruk lagi, field opsional diam-diam diabaikan dan data tersimpan tanpa nilai itu. Dengan model, setiap field punya tipe yang jelas (`int`, `int?`, `DateTime`), jadi kesalahan tipe sudah ditangkap analyzer sebelum aplikasi dijalankan. Semua aturan serialisasi juga berada di satu tempat, bukan tersebar di setiap formulir.

   `@JsonKey(includeToJson: false)` memastikan field yang ditentukan server tidak ikut terkirim saat POST atau PATCH. Di model `Education` dan `Experience`, field ini adalah `id`, `star_count`, `is_starred`, dan `starred_by_names`. DRF memang menandainya sebagai `read_only_fields` sehingga nilainya diabaikan, tetapi mengirimnya tetap menyesatkan. Contohnya, objek hasil `fromJson` yang dipakai ulang untuk PATCH bisa terlihat seolah klien mengubah jumlah bintang. Nilai default seperti `defaultValue: ''` untuk `project`, `technologies`, dan `thumbnail` juga mencegah crash saat field itu kosong atau `null` di JSON.

   Bug nyata yang dicegah pendekatan ini di model `Experience` adalah format tanggal. `started_at` dan `ended_at` di Django adalah `DateField`, sedangkan `DateTime.toIso8601String()` bawaan Dart menghasilkan `2026-01-10T00:00:00.000`. DRF menolak format itu dengan 400 karena mengharapkan `YYYY-MM-DD`. Kalau widget menyusun map sendiri, setiap formulir harus ingat memformat tanggal dengan benar, dan cukup satu tempat yang lupa untuk memunculkan bug. Di model, `@DateOnlyConverter()` dipasang sekali di level kelas sehingga semua field `DateTime` di `Experience` otomatis dikirim sebagai `2026-01-10`. Perilaku ini dikunci oleh test `POST mengirim tanggal format YYYY-MM-DD` di `test/api_client_test.dart`. Saya juga menemukan jebakan lain dari generator: default constructor `this.category = defaultCategory` disalin apa adanya ke `experience.g.dart` tanpa nama kelas, sehingga kompilasi gagal. Solusinya adalah menulis `Experience.defaultCategory`. Error seperti ini muncul saat build, bukan saat runtime di tangan pengguna, dan itulah kelebihan code generation dibanding map mentah.

2. `build()` bisa dipanggil berkali-kali kapan saja: saat `setState`, saat `AuthState` memanggil `notifyListeners()`, saat ukuran layar berubah, saat papan ketik muncul, atau saat drawer dibuka. Kalau `future: context.read<ApiClient>().getEducation()` ditulis langsung di `build()`, setiap rebuild membuat `Future` baru dan mengirim permintaan HTTP baru. `FutureBuilder` melihat objek `Future` yang berbeda lalu kembali ke kondisi `waiting`, sehingga daftar berkedip menjadi spinner. Server menerima permintaan berulang tanpa alasan, dan pada kasus terburuk terjadi loop: respons datang, sesuatu memicu rebuild, lalu permintaan baru dikirim lagi. `initState()` hanya dijalankan sekali saat `State` dibuat, jadi `_educationFuture` disimpan di field dan `FutureBuilder` terus memakai objek yang sama. Permintaan baru hanya dibuat ketika memang diminta, yaitu lewat `_reload()` dari `RefreshIndicator`, tombol Retry, atau setelah formulir mengembalikan `true`. Di `_reload()`, `Future` baru dimasukkan ke state lewat `setState`, lalu `RefreshIndicator` menunggu `Future` itu selesai. Errornya sengaja ditelan di sana karena sudah ditampilkan oleh `FutureBuilder`. Bug ini saya temukan lewat test: tanpa penanganan itu, pull-to-refresh saat server error memunculkan exception yang tidak tertangkap.

   `ApiClient` melempar `ApiException` alih-alih mengembalikan `null` karena `null` tidak membawa informasi. Pemanggil tidak bisa membedakan "server mati (500)", "token kedaluwarsa (401)", "akun tidak punya izin (403)", dan "data tidak valid (400)", padahal keempatnya butuh reaksi yang berbeda. Di aplikasi ini, `handleApiError` memakai `statusCode` untuk menghapus sesi dan membuka login pada 401, menampilkan pesan izin pada 403, dan menampilkan kode status untuk error lain. Exception juga tidak bisa diabaikan secara diam-diam. Kalau `createEducation` mengembalikan `Education?`, pemanggil yang lupa memeriksa `null` akan menampilkan dialog "berhasil" padahal data tidak tersimpan. Exception yang tidak ditangkap pasti terlihat, dan `FutureBuilder` sudah punya jalur khusus untuknya lewat `snapshot.hasError`. Tipe kembalian juga jadi jujur: `Future<List<Education>>` berarti daftar memang ada, sehingga UI tidak perlu dipenuhi pemeriksaan `null`.

3. `SessionAuthentication` memakai cookie `sessionid` yang dibuat Django setelah `login()`. Browser menyimpan cookie itu dan mengirimkannya otomatis di setiap permintaan ke domain yang sama. Karena dikirim otomatis, permintaan yang mengubah data harus dilindungi dari CSRF dengan cookie `csrftoken` dan header `X-CSRFToken`. Cara ini cocok untuk template Django dan AJAX dari Tutorial 04 dan 07 karena halaman dan API berada di origin yang sama dan browser sudah mengurus cookie.

   `TokenAuthentication` memakai token acak yang disimpan di tabel `authtoken_token`. Klien menukar username dan password dengan token di `/api/v1/auth/token/`, lalu mengirimkannya secara eksplisit di header `Authorization: Token <key>`. Aplikasi Flutter bukan browser. Package `http` tidak punya cookie jar bawaan, apalagi mekanisme CSRF, dan di Flutter Web permintaan lintas origin dari `localhost` ke backend juga tidak membawa cookie session tanpa konfigurasi CORS tambahan. Header yang dipasang sendiri oleh klien lebih sederhana, bisa diatur penuh oleh `AuthState`, dan tidak rentan CSRF karena browser tidak pernah melampirkannya secara otomatis. Mencabut akses juga mudah: menghapus satu baris token di Django Admin langsung membuat permintaan berikutnya mendapat 401. Skenario inilah yang diuji di Tugas 9. Kekurangannya, token DRF bawaan tidak punya masa berlaku, jadi harus diperlakukan seperti password dan dihapus lewat `/api/v1/auth/logout/` saat logout.

   `SessionAuthentication` tetap diaktifkan di `REST_FRAMEWORK['DEFAULT_AUTHENTICATION_CLASSES']` karena backend yang sama masih melayani web portofolio. Halaman Django yang sudah login dan browsable API DRF tetap bisa memanggil endpoint `/api/v1/` memakai session tanpa harus membuat token. DRF mencoba setiap kelas autentikasi secara berurutan. Permintaan Flutter dikenali lewat header `Authorization`, sedangkan permintaan browser dikenali lewat cookie. Jadi satu API bisa melayani dua jenis klien tanpa duplikasi endpoint, dan aturan izinnya tetap sama karena `IsPortfolioOwnerOrEditorOrReadOnly` hanya melihat `request.user`, bukan cara user itu terautentikasi.

4. Job `build` memanggil reusable workflow `VeryGoodOpenSource/very_good_workflows/.github/workflows/flutter_package.yml@v2`. Di balik layar, workflow ini:
   - checkout kode dan memasang Flutter dengan `subosito/flutter-action`;
   - mengaktifkan `very_good_cli` lalu menjalankan `very_good packages get --recursive`;
   - menjalankan langkah `setup` yang saya isi `dart run build_runner build --delete-conflicting-outputs`;
   - memeriksa format dengan `dart format --set-exit-if-changed`;
   - menganalisis kode dengan `flutter analyze`;
   - menjalankan `very_good test --coverage --optimization --test-randomize-ordering-seed random`.

   Test dijalankan dalam urutan acak, sehingga test yang diam-diam bergantung pada test lain akan gagal. Coverage juga diukur, dengan `**/*.g.dart` dikecualikan dan batas minimum yang saya set 0. Job ini adalah quality gate: kalau format, analyzer, atau test gagal, pipeline merah.

   Job `build_apk` memakai `needs: build`, jadi hanya berjalan setelah quality gate lulus. Job ini menyiapkan Flutter stable, menjalankan `flutter pub get` dan `build_runner`, lalu `flutter build apk --release` dengan `--dart-define=API_BASE_URL` dari repository variable. Jika variabel itu kosong, dipakai URL PWS supaya APK tidak ter-build dengan base URL kosong. Hasilnya diunggah dengan `actions/upload-artifact` sebagai `app-release-apk`. Pemisahan ini membuat APK yang bisa diunduh asisten dosen selalu berasal dari commit yang sudah lolos format, analyzer, dan test. Job APK yang lebih lambat juga tidak membuang waktu runner untuk commit yang memang rusak.

   `*.g.dart` dimasukkan ke `.gitignore` karena berkas itu adalah hasil turunan yang sepenuhnya ditentukan oleh model sumber dan versi `json_serializable`. Kalau ikut di-commit, setiap perubahan model menghasilkan diff besar yang tidak ditulis manusia, rawan konflik merge, dan bisa tidak sinkron dengan model kalau seseorang lupa menjalankan `build_runner`. CI tidak membutuhkan berkas itu dari repositori. Kedua job membuatnya ulang dari sumber, lewat input `setup` di job `build` dan langkah `build_runner` di job `build_apk`, sebelum analyzer dan compiler berjalan. Hal ini sekaligus membuktikan bahwa kode yang di-commit benar-benar bisa di-generate ulang dari nol, sama seperti yang dialami asisten dosen setelah clone. Berkas yang sama juga dikecualikan di `analysis_options.yaml`, karena kode hasil generator tidak perlu dinilai oleh aturan lint yang ditujukan untuk kode tulisan tangan.
