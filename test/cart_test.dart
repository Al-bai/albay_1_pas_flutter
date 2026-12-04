import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:albay_1_pas_flutter/components/cart_card.dart';
import 'package:albay_1_pas_flutter/controllers/cart_controller.dart';
import 'package:albay_1_pas_flutter/menu/home_page.dart';
import 'package:albay_1_pas_flutter/models/makanan_model.dart';
import 'package:albay_1_pas_flutter/routes.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  final nasiGoreng = MakananModel(
    namaMakanan: 'Nasi Goreng Spesial',
    harga: '25.000',
    deskripsi: 'Nasi goreng spesial',
    gambarPath: 'assets/images/nasgor.jpg',
  );

  final ayamBakar = MakananModel(
    namaMakanan: 'Ayam Bakar Madu',
    harga: '30.000',
    deskripsi: 'Ayam bakar madu',
    gambarPath: 'assets/images/ayambakar.jpg',
  );

  test('CartController menghitung subtotal, diskon 10%, PPN 12%, dan total', () {
    final cart = CartController.to;

    cart.tambahPesanan(nasiGoreng, jumlah: 2, showFeedback: false); // 50.000
    cart.tambahPesanan(ayamBakar, jumlah: 1, showFeedback: false); // 30.000
    cart.tambahPesanan(nasiGoreng, jumlah: 1, showFeedback: false); // +25.000 = 105.000

    expect(cart.items.length, 2);
    expect(cart.totalItem, 4);
    expect(cart.subtotal, 105000);
    expect(cart.diskon, 10500); // 10% dari 105.000
    expect(cart.hargaSetelahDiskon, 94500);
    expect(cart.ppn, 11340); // 12% dari 94.500
    expect(cart.totalBayar, 105840);

    cart.kurangJumlahItem(0);
    expect(cart.items[0].jumlah, 2);
    cart.hapusItem(1);
    expect(cart.items.length, 1);
    cart.kosongkanCart();
    expect(cart.items, isEmpty);
  });

  testWidgets('CartCard menampung seluruh pesanan dan memunculkan resi pembayaran', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: const CartCard(),
          ),
        ),
      ),
    );

    expect(find.textContaining('Cart masih kosong'), findsOneWidget);

    final cart = CartController.to;
    cart.tambahPesanan(nasiGoreng, jumlah: 2, showFeedback: false); // 50.000
    cart.tambahPesanan(ayamBakar, jumlah: 1, showFeedback: false); // 30.000
    // Subtotal = 80.000, Diskon 10% = 8.000, DPP = 72.000, PPN 12% = 8.640, Total = 80.640
    await tester.pumpAndSettle();

    expect(find.text('Nasi Goreng Spesial'), findsOneWidget);
    expect(find.text('Ayam Bakar Madu'), findsOneWidget);
    expect(find.text('Rp 80.000'), findsOneWidget);
    expect(find.text('- Rp 8.000'), findsOneWidget);
    expect(find.text('+ Rp 8.640'), findsOneWidget);
    expect(find.text('Rp 80.640'), findsOneWidget);

    await tester.ensureVisible(find.text('Bayar Sekarang'));
    await tester.tap(find.text('Bayar Sekarang'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Resi Pembayaran'), findsOneWidget);
    expect(find.text('Notifikasi Resi Pembayaran'), findsOneWidget);
    expect(find.text('Rp 80.640'), findsOneWidget);
    expect(cart.items, isEmpty);

    await tester.ensureVisible(find.text('Tutup Resi'));
    await tester.tap(find.text('Tutup Resi'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('HomePage menambahkan menu ke CartCard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: Routes.myPages,
        home: HomePage(),
      ),
    );

    expect(find.text('Cart Pesanan'), findsOneWidget);
    expect(find.text('Nasi Goreng Spesial'), findsOneWidget);

    // Tap tombol "Tambah" pertama pada daftar menu
    await tester.tap(find.text('Tambah').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Item sekarang tampil di dalam CartCard juga
    expect(find.text('1 porsi (1 menu)'), findsOneWidget);
    expect(find.text('- Rp 2.500'), findsOneWidget);
    expect(find.text('+ Rp 2.700'), findsOneWidget);
    expect(find.text('Rp 25.200'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
