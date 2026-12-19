<p align="center">
  <img src="assets/icon/app_icon.png" alt="Logo ListKu" width="110" />
</p>

<h1 align="center">ListKu — Catatan Belanja Harian</h1>

<p align="center">
  Aplikasi pencatatan dan pengelolaan belanja harian berbasis mobile (<i>offline-first</i>) menggunakan Flutter, Material 3, SQLite (<code>sqflite</code>), Provider, dan grafik pengeluaran <code>fl_chart</code>.
</p>

---

## Identitas Pengembang

| Keterangan | Detail |
| --- | --- |
| **Nama** | Muhamad Firman Syah |
| **NIM** | 701240013 |
| **Nama Aplikasi** | ListKu |
| **Application ID** | `com.listku.app` |
| **Versi Rilis** | `v1.0.0` |

---

## Fitur Utama

1. **Beranda Dinamis (`DashboardScreen`)**
   - Sapaan otomatis dan latar *Hero Card* yang berubah mengikuti waktu (pagi/siang dengan matahari & awan, sore senja hangat, malam dengan bulan sabit & bintang), dilengkapi tombol pratinjau suasana.
   - Ringkasan total estimasi belanja aktif, progres jumlah barang yang sudah dibeli, 4 kartu statistik, daftar belanja terbaru, serta panduan cara pakai cepat 3 langkah.
2. **Daftar Belanja & Pilihan Cepat (`ShoppingListsScreen` & `ListFormDialog`)**
   - Pembuatan daftar belanja baru dengan pilihan cepat **Belanja Harian**, **Belanja Mingguan**, dan **Belanja Bulanan** (tetap bisa diketik manual), langsung membuka halaman isi barang.
   - Ubah nama daftar, urutkan terbaru/terlama, pencarian nama daftar, tandai selesai, serta konfirmasi dialog sebelum menghapus permanen.
3. **Detail Daftar, Barang, & Harga Aktual (`ShoppingDetailScreen` & `AddItemScreen`)**
   - Tambah/edit barang dengan kategori, jumlah, satuan, dan **estimasi harga opsional**, plus tombol **Simpan & Tambah Lagi** untuk input banyak barang sekaligus.
   - Saat barang dicentang sudah dibeli, pengguna dapat memasukkan **harga aktual satuan** untuk menghitung pengeluaran nyata dan sisa anggaran secara otomatis.
   - Pencarian nama barang, filter status (**Semua**, **Belum Dibeli**, **Sudah Dibeli**), dan filter kategori.
4. **Statistik Pengeluaran & Grafik (`StatisticsScreen` & `SpendingChartCard`)**
   - Perbandingan **Estimasi vs Aktual** (*Lebih Hemat* / *Lebih Boros*).
   - Grafik donat interaktif (`PieChart` dari `fl_chart`) untuk melihat distribusi pengeluaran per kategori dan 3 kategori pengeluaran terbesar.
5. **Riwayat Belanja (`HistoryScreen`)**
   - Menyimpan arsip daftar belanja yang sudah ditandai selesai dalam mode *read-only* agar catatan tetap konsisten, lengkap dengan filter periode (**Semua Waktu**, **7 Hari Terakhir**, **30 Hari Terakhir**) dan pencarian.
6. **Penyimpanan Lokal Offline**
   - Menggunakan **SQLite (`sqflite`)** pada Android (`listku.db`) dengan relasi *foreign key* `ON DELETE CASCADE`, serta cadangan `SharedPreferences` (`localStorage`) agar tetap dapat diuji di browser laptop (Web).

---

## Teknologi & Package

| Package | Versi / Kegunaan |
| --- | --- |
| `flutter` | Framework UI lintas platform (Material 3) |
| `provider` | State management (`ChangeNotifier` & `ChangeNotifierProvider`) |
| `sqflite` & `path` | Penyimpanan database relasional SQLite offline di Android/iOS |
| `shared_preferences` | Penyimpanan lokal browser saat dijalankan di Web laptop |
| `intl` | Pemformatan mata uang Rupiah (`Rp`) dan tanggal bahasa Indonesia (`id_ID`) |
| `fl_chart` | Grafik donat (`PieChart`) pengeluaran per kategori |
| `flutter_launcher_icons` | Generator ikon launcher standar dan *adaptive icon* Android |

---

## Struktur Folder Proyek

```text
lib/
├── database/
│   └── database_helper.dart          # Pengelola SQLite (Android) & localStorage (Web)
├── models/
│   ├── shopping_item.dart            # Model barang belanja + konversi Map
│   └── shopping_list.dart            # Model daftar belanja + status active/completed
├── providers/
│   └── shopping_provider.dart        # State management & kalkulasi statistik belanja
├── screens/
│   ├── splash_screen.dart            # Halaman pembuka aplikasi
│   ├── main_screen.dart              # Navigasi utama 4 tab (IndexedStack)
│   ├── dashboard_screen.dart         # Tab 1: Beranda & ringkasan aktif
│   ├── shopping_lists_screen.dart    # Tab 2: Pengelolaan daftar belanja aktif
│   ├── statistics_screen.dart        # Tab 3: Statistik hemat/boros & grafik fl_chart
│   ├── history_screen.dart           # Tab 4: Riwayat transaksi selesai
│   ├── shopping_detail_screen.dart   # Detail daftar, barang, checklist harga aktual
│   └── add_item_screen.dart          # Form tambah/edit barang (Simpan & Tambah Lagi)
├── services/
│   └── currency_formatter.dart       # Formatter Rupiah dan tanggal lokal id_ID
├── utils/
│   ├── app_colors.dart               # Palet warna emerald Material 3 & shadow
│   ├── app_constants.dart            # Daftar kategori, satuan, & format jumlah
│   └── app_theme.dart                # Konfigurasi ThemeData Material 3
├── widgets/
│   ├── custom_bottom_navigation.dart # Bottom NavigationBar 4 menu utama
│   ├── dashboard_sky_background.dart # CustomPaint matahari siang & bulan bintang malam
│   ├── empty_state.dart              # Tampilan saat data kosong
│   ├── error_state.dart              # Tampilan saat terjadi error + tombol coba lagi
│   ├── list_form_dialog.dart         # Dialog buat daftar (Harian/Mingguan/Bulanan)
│   ├── shopping_item_card.dart       # Kartu item belanja + status centang
│   ├── spending_chart_card.dart      # Kartu grafik donat fl_chart & legenda
│   └── summary_card.dart             # Kartu ringkasan statistik di Beranda
└── main.dart                         # Entry point & registrasi Provider
```

---

## Skema Database SQLite (`listku.db`)

- **Tabel `shopping_lists`**: `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`), `name` (`TEXT`), `created_at` (`TEXT`), `status` (`TEXT`: `'active'` / `'completed'`).
- **Tabel `shopping_items`**: `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`), `list_id` (`INTEGER`, *foreign key* ke `shopping_lists(id)` dengan `ON DELETE CASCADE`), `name` (`TEXT`), `category` (`TEXT`), `quantity` (`REAL`), `unit` (`TEXT`), `estimated_price` (`INTEGER`), `actual_price` (`INTEGER`), `is_bought` (`INTEGER`: `0` / `1`).

---

## Screenshot Aplikasi

> Letakkan file screenshot di folder [`docs/screenshots/`](docs/screenshots/README.md) agar gambar tampil otomatis di bawah ini.

| Beranda (Siang/Malam) | Daftar Belanja | Detail & Harga Aktual | Statistik (`fl_chart`) | Riwayat |
| :---: | :---: | :---: | :---: | :---: |
| ![Beranda](docs/screenshots/01_beranda_malam.png) | ![Daftar](docs/screenshots/02_daftar_belanja.png) | ![Detail](docs/screenshots/03_detail_barang.png) | ![Statistik](docs/screenshots/04_statistik_grafik.png) | ![Riwayat](docs/screenshots/05_riwayat.png) |

---

## Cara Menjalankan & Menguji Proyek

```powershell
# 1. Unduh seluruh dependensi
flutter pub get

# 2. Analisis kualitas kode
flutter analyze

# 3. Jalankan seluruh unit test & widget test
flutter test

# 4. Jalankan di HP Android atau browser Chrome
flutter run
```

---

## Unduh APK Release

File APK siap pasang (`ListKu_701240013_v1.0.0.apk`) tersedia pada halaman **Releases** di repository GitHub ini:

- Buka tab **Releases** -> unduh **`ListKu_701240013_v1.0.0.apk`** -> pasang langsung di HP Android Anda.
