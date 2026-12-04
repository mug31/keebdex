import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/favorit.dart';

/// Penyimpanan daftar favorit di perangkat.
///
/// Seluruh daftar disimpan sebagai satu string JSON di `shared_preferences`,
/// jadi urutan penambahan tetap terjaga dan memuat daftar hanya butuh satu
/// kunci. Isi yang rusak dianggap daftar kosong supaya halaman tidak gagal
/// terbuka.
class FavoritToko {
  FavoritToko._();

  static final FavoritToko instance = FavoritToko._();

  static const String kunci = 'favorit';

  Future<List<Favorit>> muat() async {
    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getString(kunci);
    if (mentah == null || mentah.isEmpty) return [];

    try {
      final isi = jsonDecode(mentah);
      if (isi is! List) return [];
      return isi
          .whereType<Map<String, dynamic>>()
          .map(Favorit.dariJson)
          .where((f) => f.folder.isNotEmpty)
          .toList();
    } on FormatException {
      return [];
    }
  }

  /// true kalau [folder] sudah tersimpan sebagai favorit.
  Future<bool> tersimpan(String folder) async =>
      (await muat()).any((f) => f.folder == folder);

  /// Menambah kalau belum ada, menghapus kalau sudah ada.
  /// Mengembalikan keadaan akhirnya: true berarti sekarang favorit.
  Future<bool> alihkan(Favorit favorit) async {
    final daftar = await muat();
    final sudah = daftar.any((f) => f.folder == favorit.folder);

    if (sudah) {
      daftar.removeWhere((f) => f.folder == favorit.folder);
    } else {
      daftar.add(favorit);
    }

    await _simpan(daftar);
    return !sudah;
  }

  Future<void> hapus(String folder) async {
    final daftar = await muat();
    daftar.removeWhere((f) => f.folder == folder);
    await _simpan(daftar);
  }

  Future<void> _simpan(List<Favorit> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      kunci,
      jsonEncode(daftar.map((f) => f.keJson()).toList()),
    );
  }
}
