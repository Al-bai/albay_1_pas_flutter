import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:albay_1_pas_flutter/components/resi_pembayaran_dialog.dart';
import 'package:albay_1_pas_flutter/models/cart_item_model.dart';
import 'package:albay_1_pas_flutter/models/makanan_model.dart';
import 'package:albay_1_pas_flutter/utils/currency_helper.dart';

/// Controller global untuk mengelola cart pesanan, diskon 10%, PPN 12%,
/// dan memunculkan notifikasi resi pembayaran.
class CartController extends GetxController {
  static CartController get to => Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController(), permanent: true);

  static const double diskonRate = 0.10;
  static const double ppnRate = 0.12;

  final RxList<CartItemModel> items = <CartItemModel>[].obs;

  int get totalItem => items.fold(0, (sum, item) => sum + item.jumlah);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get diskon => subtotal * diskonRate;

  double get hargaSetelahDiskon => subtotal - diskon;

  double get ppn => hargaSetelahDiskon * ppnRate;

  double get totalBayar => hargaSetelahDiskon + ppn;

  void tambahPesanan(
    MakananModel makanan, {
    int jumlah = 1,
    bool showFeedback = true,
  }) {
    if (jumlah <= 0) return;

    final int existingIndex = items.indexWhere(
      (item) => item.makanan.namaMakanan == makanan.namaMakanan,
    );

    if (existingIndex != -1) {
      items[existingIndex].jumlah += jumlah;
      items.refresh();
    } else {
      items.add(CartItemModel(makanan: makanan, jumlah: jumlah));
    }

    if (showFeedback) {
      Get.snackbar(
        "Ditambahkan ke Cart",
        "${makanan.namaMakanan} ($jumlah porsi) masuk ke cart pesanan",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blueAccent,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void tambahJumlahItem(int index) {
    if (index < 0 || index >= items.length) return;
    items[index].jumlah++;
    items.refresh();
  }

  void kurangJumlahItem(int index) {
    if (index < 0 || index >= items.length) return;
    if (items[index].jumlah > 1) {
      items[index].jumlah--;
      items.refresh();
    } else {
      items.removeAt(index);
    }
  }

  void hapusItem(int index) {
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
  }

  void kosongkanCart() {
    items.clear();
  }

  void bayarSemuaPesanan() {
    if (items.isEmpty) {
      Get.snackbar(
        "Cart Kosong",
        "Tambahkan pesanan terlebih dahulu sebelum membayar.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    // Snapshot item & nominal sebelum cart dikosongkan
    final List<CartItemModel> pesananDibayar = items
        .map((e) => CartItemModel(makanan: e.makanan, jumlah: e.jumlah))
        .toList();
    final double hargaSubtotal = subtotal;
    final double nominalDiskon = diskon;
    final double nominalPpn = ppn;
    final double nominalTotal = totalBayar;

    final DateTime now = DateTime.now();
    final String nomorResi =
        "RESI-${now.year}${_twoDigits(now.month)}${_twoDigits(now.day)}-${now.millisecondsSinceEpoch.toString().substring(8)}";
    final String waktuTransaksi =
        "${_twoDigits(now.day)}/${_twoDigits(now.month)}/${now.year} ${_twoDigits(now.hour)}:${_twoDigits(now.minute)}";

    items.clear();

    showResiPembayaranNotification(
      nomorResi: nomorResi,
      waktuTransaksi: waktuTransaksi,
      pesanan: pesananDibayar,
      subtotal: CurrencyHelper.formatRupiah(hargaSubtotal),
      diskon: CurrencyHelper.formatRupiah(nominalDiskon),
      ppn: CurrencyHelper.formatRupiah(nominalPpn),
      totalBayar: CurrencyHelper.formatRupiah(nominalTotal),
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
