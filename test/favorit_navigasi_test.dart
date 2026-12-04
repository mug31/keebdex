import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keebdex/view/daftar_keyboard_page.dart';
import 'package:keebdex/view/favorit_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Rute yang dipakai sama dengan `main.dart`, tanpa perlu menjalankan
/// seluruh aplikasi. Halaman daftar memang memanggil API; di lingkungan uji
/// permintaan itu gagal dan halaman menampilkan keadaan galat, tetapi bagian
/// kepala halaman tetap tergambar sehingga navigasinya bisa diuji.
Widget _aplikasi() => MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => const DaftarKeyboardPage(),
    '/favorit': (context) => const FavoritPage(),
  },
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('tombol di kepala daftar membuka halaman favorit', (
    tester,
  ) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pump();

    expect(find.byType(FavoritPage), findsNothing);

    await tester.tap(find.byTooltip('Keyboard favorit'));
    await tester.pumpAndSettle();

    expect(find.byType(FavoritPage), findsOneWidget);
    expect(find.text('Belum ada favorit'), findsOneWidget);
  });

  testWidgets('halaman favorit menampilkan isi simpanan dan bisa menghapus', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'favorit': '[{"folder":"keebio/iris","nama":"Iris","pembuat":"Keebio"}]',
    });

    await tester.pumpWidget(const MaterialApp(home: FavoritPage()));
    await tester.pumpAndSettle();

    expect(find.text('Iris'), findsOneWidget);
    expect(find.text('Keebio'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus dari favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada favorit'), findsOneWidget);
  });

  testWidgets('tombol kembali pada halaman favorit menutup halaman', (
    tester,
  ) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pump();

    await tester.tap(find.byTooltip('Keyboard favorit'));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritPage), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    expect(find.byType(FavoritPage), findsNothing);
    expect(find.byType(DaftarKeyboardPage), findsOneWidget);
  });
}
