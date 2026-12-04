import 'package:flutter/material.dart';

import '../theme.dart';

/// Bilah judul halaman selain daftar: tombol kembali di kiri, judul di
/// sampingnya. Dipakai halaman Tentang dan Favorit supaya jarak, warna, dan
/// ukuran tombol kembalinya sama.
class BilahAtas extends StatelessWidget {
  const BilahAtas({super.key, required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 20, 14),
      decoration: const BoxDecoration(color: Warna.permukaan),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Warna.teks, size: 22),
            tooltip: 'Kembali',
          ),
          Expanded(
            child: Text(
              judul,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Warna.teks,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
