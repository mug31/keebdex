# Keebdex — Katalog Keyboard Custom QMK

Aplikasi mobile Flutter yang menampilkan katalog keyboard custom beserta
spesifikasinya. Seluruh data diambil langsung dari **QMK Keyboards API**
saat aplikasi dijalankan; tidak ada data yang ditanam di dalam kode.

Dikerjakan sebagai tugas Ujian Tengah Semester mata kuliah Pemrograman
Mobile.

| | |
|---|---|
| Nama | Muktibaskara Kusbianto |
| NIM | 240605110182 |
| Kelas | A |
| Jurusan | Teknik Informatika |
| Institusi | UIN Maulana Malik Ibrahim Malang |

## Tema dan tujuan

Keyboard mekanis custom punya ekosistem yang luas: ribuan papan dari ratusan
pembuat, masing-masing dengan mikrokontroler, jumlah tombol, dan dukungan
fitur firmware yang berbeda. Informasi itu tersebar di berkas konfigurasi
repositori QMK dan tidak nyaman dibaca lewat ponsel.

Keebdex mengumpulkannya menjadi satu katalog yang bisa ditelusuri: pengguna
mencari papan yang diminati, lalu melihat spesifikasi teknisnya dan bentuk
susunan tombolnya tanpa perlu membuka repositori firmware.

## Sumber data

[QMK Keyboards API](https://keyboards.qmk.fm) — publik, tanpa kunci API.

| Endpoint | Kegunaan |
|---|---|
| `GET /v1/keyboard_list.json` | Daftar seluruh folder keyboard yang didukung QMK (±3.760 papan) |
| `GET /v1/keyboards/<folder>/info.json` | Spesifikasi satu keyboard: pabrikan, prosesor, bootloader, matriks, fitur, dan koordinat tiap tombol |

## Rancangan antarmuka

Desain awal disusun di Figma sebelum penulisan kode, mencakup panel fondasi
(palet warna dan tipografi) serta tiga layar berukuran 390 x 844 piksel.

https://www.figma.com/design/Y7X8yN2RVf55LEwUIMVYaI

## Laporan

Laporan lengkap dalam format PDF, memuat perancangan antarmuka, implementasi,
serta penjelasan pengambilan dan pengolahan data dari API.

https://drive.google.com/file/d/1qi1p6P3OM_eB8XiGrEAYuicgzbPk7yVO/view?usp=sharing

## Daftar halaman

| Halaman | Rute | Fungsi |
|---|---|---|
| Daftar Keyboard | `/` | Menampilkan seluruh keyboard dari API. Dilengkapi kotak pencarian (nama, merek, atau folder) dan chip penyaring merek. |
| Detail Keyboard | `/detail` | Spesifikasi lengkap satu keyboard, denah tombol yang digambar dari koordinat API, pemilih varian susunan, serta daftar fitur firmware. |
| Favorit | `/favorit` | Daftar keyboard yang ditandai favorit oleh pengguna, disimpan di perangkat. |
| Tentang | `/tentang` | Keterangan aplikasi, endpoint yang dipakai, dan identitas penyusun. |

Perpindahan halaman memakai named route melalui `Navigator.pushNamed`.
Rute `/detail` dibuat lewat `onGenerateRoute` karena perlu menerima
argumen berupa folder keyboard yang dipilih.

## Tangkapan layar

| Daftar Keyboard | Detail Keyboard | Tentang |
|---|---|---|
| ![Daftar keyboard](docs/screenshots/01-daftar.png) | ![Detail keyboard](docs/screenshots/02-detail.png) | ![Tentang](docs/screenshots/06-tentang.png) |

| Detail setelah ditandai favorit | Favorit terisi | Favorit kosong |
|---|---|---|
| ![SnackBar favorit](docs/screenshots/03-detail-favorit.png) | ![Favorit terisi](docs/screenshots/04-favorit-isi.png) | ![Favorit kosong](docs/screenshots/05-favorit-kosong.png) |

Semua tangkapan layar diambil dari build web aplikasi pada ukuran layar
ponsel 412 x 915 piksel dengan tema gelap bawaan aplikasi.

## Fitur

- Pengambilan data dari dua endpoint API dengan `package:http`.
- Pencarian langsung pada daftar hasil unduhan.
- Penyaringan berdasarkan merek.
- **Penggambaran denah keyboard dari data API.** Field `layouts` berisi
  koordinat `x`, `y`, lebar, dan tinggi setiap tombol dalam satuan unit
  keycap. Aplikasi mengubahnya menjadi widget sehingga bentuk fisik papan
  tergambar tanpa mengunduh gambar apa pun.
- Pemilih varian susunan tombol untuk keyboard yang menyediakan lebih dari
  satu layout.
- Tombol kembali ke atas pada daftar dan halaman detail. Tombolnya baru muncul
  setelah guliran melewati 400 piksel, sehingga tidak menutupi isi ketika belum
  dibutuhkan.
- Penyimpanan hasil permintaan di memori, sehingga membuka halaman yang sama
  dua kali tidak mengunduh ulang.
- Penanganan keadaan memuat, kosong, dan gagal, lengkap dengan tombol coba
  lagi ketika jaringan bermasalah.

## UAS — Halaman Favorit

Halaman keempat berupa daftar keyboard yang ditandai favorit oleh pengguna.
Penandaannya dilakukan dari halaman detail, lalu daftarnya dibaca kembali
tanpa memanggil API.

**Fitur**

- Tombol hati di bilah atas halaman Detail Keyboard untuk menambah atau
  melepas favorit. Ikon terisi ketika keyboard sudah tersimpan, dan setiap
  perubahan memunculkan SnackBar sebagai umpan balik. Saat ditambahkan,
  SnackBar menyediakan tombol **Lihat** yang langsung membuka halaman favorit.
- Favorit disimpan di perangkat dengan `shared_preferences` dalam bentuk satu
  string JSON. Yang dicatat hanya `folder`, `nama`, dan `pembuat`, sehingga
  halaman favorit tidak perlu memanggil API untuk menampilkan daftarnya dan
  tetap bisa dibuka tanpa koneksi internet.
- Daftar favorit bisa dihapus satu per satu lewat ikon tempat sampah pada
  tiap kartu, juga disertai SnackBar.
- Keadaan kosong ditampilkan dengan pesan **Belum ada favorit** beserta
  petunjuk cara menambahkannya.
- Setiap kartu favorit bisa ditekan untuk membuka halaman detail keyboard
  yang bersangkutan, memakai rute `/detail` yang sudah ada.

**Rute dan navigasi**

| Dari | Aksi | Ke |
|---|---|---|
| Daftar Keyboard | ikon hati di kepala halaman | `/favorit` |
| Detail Keyboard | tombol **Lihat** pada SnackBar | `/favorit` |
| Favorit | tekan kartu | `/detail` (argumen: folder keyboard) |
| Favorit | tombol panah di bilah atas | kembali ke halaman sebelumnya |

Rute `/favorit` didaftarkan pada `routes` di `lib/main.dart`, mengikuti pola
rute `/` dan `/tentang`.

**Berkas yang terlibat**

| Berkas | Peran |
|---|---|
| `lib/view/favorit_page.dart` | halaman daftar favorit, termasuk keadaan kosong |
| `lib/service/favorit_toko.dart` | baca, tambah/lepas, dan hapus favorit di `shared_preferences` |
| `lib/model/favorit.dart` | data satu favorit: folder, nama, pembuat |
| `lib/widget/bilah_atas.dart` | bilah judul dengan tombol kembali, dipakai halaman Favorit dan Tentang |
| `lib/widget/kartu_keyboard.dart` | kartu daftar, kini menerima tombol aksi tambahan di ujung kanan |
| `lib/view/detail_keyboard_page.dart` | tombol hati, pembacaan status favorit, dan SnackBar |
| `lib/view/daftar_keyboard_page.dart` | tombol menuju halaman favorit di kepala halaman |

**Galeri antarmuka**: lihat bagian [Tangkapan layar](#tangkapan-layar) di atas,
yang memuat seluruh halaman aplikasi termasuk halaman favorit.

**Pengujian**

| Berkas | Cakupan |
|---|---|
| `test/favorit_toko_test.dart` | simpan, lepas, dan hapus favorit; urutan daftar; isi tersimpan yang rusak |
| `test/favorit_navigasi_test.dart` | navigasi daftar ke favorit, tampilan isi simpanan, hapus dari halaman favorit, tombol kembali |

**Berkas APK**

Build release Android tersedia di halaman rilis:
https://github.com/mug31/keebdex/releases/tag/uas-favorit
(`keebdex-uas.apk`, ±48 MB)

## Struktur proyek

```
lib/
├── main.dart                        konfigurasi MaterialApp dan rute
├── theme.dart                       palet warna dan tipografi
├── model/
│   ├── keyboard_ringkas.dart        entri daftar, memecah folder jadi merek + model
│   ├── keyboard_detail.dart         spesifikasi lengkap, denah, dan tombol
│   └── favorit.dart                 data satu favorit yang disimpan di perangkat
├── service/
│   ├── qmk_api.dart                 permintaan HTTP dan penguraian JSON
│   └── favorit_toko.dart            baca/tulis daftar favorit ke shared_preferences
├── view/
│   ├── daftar_keyboard_page.dart    halaman daftar
│   ├── detail_keyboard_page.dart    halaman detail
│   ├── favorit_page.dart            halaman favorit
│   └── tentang_page.dart            halaman tentang
└── widget/
    ├── bilah_atas.dart              bilah judul dengan tombol kembali
    ├── kartu_keyboard.dart          kartu daftar dan chip merek
    ├── denah_keyboard.dart          penggambar denah tombol
    ├── tombol_ke_atas.dart          tombol kembali ke awal daftar
    └── status.dart                  tampilan memuat dan gagal
```

Seluruh permintaan jaringan terpusat di `lib/service/qmk_api.dart`, sehingga
halaman hanya berurusan dengan objek model, bukan dengan JSON mentah.

## Cara menjalankan

Dibutuhkan Flutter SDK 3.47 atau lebih baru.

```bash
git clone https://github.com/mug31/keebdex.git
cd keebdex
flutter pub get
flutter run
```

Sasaran utama aplikasi adalah Android. Sasaran Linux ikut disertakan pada
proyek agar tampilan dapat diperiksa dengan cepat di komputer saat
pengembangan (`flutter run -d linux`).

Aplikasi memerlukan koneksi internet karena seluruh datanya diambil dari API.
Izin `android.permission.INTERNET` sudah dideklarasikan di
`android/app/src/main/AndroidManifest.xml`.

Menjalankan pengujian unit:

```bash
flutter test
```

## Unduhan APK

Berkas pemasangan Android (release) tersedia di halaman rilis:

https://github.com/mug31/keebdex/releases/latest

## Paket yang dipakai

| Paket | Versi | Kegunaan |
|---|---|---|
| `http` | ^1.5.0 | Permintaan GET ke QMK Keyboards API |
| `google_fonts` | ^9.0.0 | Huruf Inter untuk antarmuka dan JetBrains Mono untuk nilai teknis |
| `cupertino_icons` | ^1.0.8 | Set ikon bawaan |
| `shared_preferences` | ^2.5.6 | Menyimpan daftar favorit di perangkat |

## Lisensi data

Data keyboard milik proyek QMK Firmware dan para kontributornya, diakses
melalui API publik mereka. Aplikasi ini dibuat untuk keperluan akademik.
