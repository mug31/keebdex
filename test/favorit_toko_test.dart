import 'package:flutter_test/flutter_test.dart';
import 'package:keebdex/model/favorit.dart';
import 'package:keebdex/service/favorit_toko.dart';
import 'package:shared_preferences/shared_preferences.dart';

Favorit _contoh(String folder) =>
    Favorit(folder: folder, nama: 'Nama $folder', pembuat: 'Pembuat');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('daftar kosong saat belum pernah menyimpan apa pun', () async {
    expect(await FavoritToko.instance.muat(), isEmpty);
  });

  test('menandai favorit menyimpan folder, nama, dan pembuat', () async {
    final jadi = await FavoritToko.instance.alihkan(_contoh('keebio/iris'));

    expect(jadi, isTrue);
    final daftar = await FavoritToko.instance.muat();
    expect(daftar, hasLength(1));
    expect(daftar.single.folder, 'keebio/iris');
    expect(daftar.single.nama, 'Nama keebio/iris');
    expect(daftar.single.pembuat, 'Pembuat');
    expect(await FavoritToko.instance.tersimpan('keebio/iris'), isTrue);
  });

  test('menekan lagi menghapus dari favorit', () async {
    await FavoritToko.instance.alihkan(_contoh('a/b'));
    final jadi = await FavoritToko.instance.alihkan(_contoh('a/b'));

    expect(jadi, isFalse);
    expect(await FavoritToko.instance.muat(), isEmpty);
    expect(await FavoritToko.instance.tersimpan('a/b'), isFalse);
  });

  test('hapus hanya membuang folder yang diminta', () async {
    await FavoritToko.instance.alihkan(_contoh('a/b'));
    await FavoritToko.instance.alihkan(_contoh('c/d'));

    await FavoritToko.instance.hapus('a/b');

    final daftar = await FavoritToko.instance.muat();
    expect(daftar.map((f) => f.folder), ['c/d']);
  });

  test('urutan penambahan tetap terjaga setelah dibaca ulang', () async {
    for (final folder in ['satu/a', 'dua/b', 'tiga/c']) {
      await FavoritToko.instance.alihkan(_contoh(folder));
    }

    final daftar = await FavoritToko.instance.muat();
    expect(daftar.map((f) => f.folder), ['satu/a', 'dua/b', 'tiga/c']);
  });

  test('isi tersimpan rusak dianggap kosong, bukan melempar galat', () async {
    SharedPreferences.setMockInitialValues({'favorit': '{bukan json'});

    expect(await FavoritToko.instance.muat(), isEmpty);
  });
}
