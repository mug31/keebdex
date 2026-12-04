import 'package:flutter/material.dart';

import '../model/favorit.dart';
import '../model/keyboard_ringkas.dart';
import '../service/favorit_toko.dart';
import '../theme.dart';
import '../widget/bilah_atas.dart';
import '../widget/kartu_keyboard.dart';

/// Halaman keempat: keyboard yang sudah ditandai favorit.
///
/// Isinya dibaca dari penyimpanan lokal, bukan dari API, sehingga daftar
/// tetap muncul walau perangkat sedang tanpa koneksi.
class FavoritPage extends StatefulWidget {
  const FavoritPage({super.key});

  @override
  State<FavoritPage> createState() => _FavoritPageState();
}

class _FavoritPageState extends State<FavoritPage> {
  List<Favorit>? _daftar;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final daftar = await FavoritToko.instance.muat();
    if (!mounted) return;
    setState(() => _daftar = daftar);
  }

  Future<void> _hapus(Favorit favorit) async {
    await FavoritToko.instance.hapus(favorit.folder);
    await _muat();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${favorit.nama} dihapus dari favorit'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _bukaDetail(String folder) async {
    await Navigator.pushNamed(context, '/detail', arguments: folder);
    // Status favorit bisa berubah di halaman detail, jadi daftar dibaca
    // ulang ketika pengguna kembali ke halaman ini.
    await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BilahAtas(judul: 'Favorit'),
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _isi() {
    final daftar = _daftar;
    if (daftar == null) return const SizedBox.shrink();
    if (daftar.isEmpty) return const _Kosong();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Row(
            children: [
              Text(
                '${daftar.length} keyboard disimpan',
                style: gayaMono(ukuran: 11, warna: Warna.teksRedup),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
            itemCount: daftar.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final favorit = daftar[i];
              return KartuKeyboard(
                keyboard: KeyboardRingkas(
                  folder: favorit.folder,
                  merek: favorit.pembuat,
                  model: favorit.nama,
                ),
                onTap: () => _bukaDetail(favorit.folder),
                aksi: IconButton(
                  onPressed: () => _hapus(favorit),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Warna.teksRedup,
                    size: 20,
                  ),
                  tooltip: 'Hapus dari favorit',
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Keadaan ketika belum ada satu pun keyboard yang disimpan.
class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border, size: 42, color: Warna.garis),
            const SizedBox(height: 14),
            const Text(
              'Belum ada favorit',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Warna.teks,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Buka detail sebuah keyboard, lalu tekan ikon hati untuk '
              'menyimpannya ke sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Warna.teksRedup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
