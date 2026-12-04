/// Satu keyboard yang ditandai favorit.
///
/// Inilah yang disimpan di perangkat, bukan seluruh spesifikasi. Tiga data
/// ini cukup untuk menampilkan daftar favorit tanpa memanggil API; folder
/// dipakai sebagai kunci sekaligus argumen rute `/detail`.
class Favorit {
  const Favorit({
    required this.folder,
    required this.nama,
    required this.pembuat,
  });

  final String folder;
  final String nama;
  final String pembuat;

  Map<String, dynamic> keJson() => {
    'folder': folder,
    'nama': nama,
    'pembuat': pembuat,
  };

  factory Favorit.dariJson(Map<String, dynamic> json) => Favorit(
    folder: json['folder'] as String? ?? '',
    nama: json['nama'] as String? ?? '',
    pembuat: json['pembuat'] as String? ?? '',
  );
}
