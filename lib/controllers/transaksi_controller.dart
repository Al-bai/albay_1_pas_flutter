import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:albay_1_pas_flutter/components/resi_pembayaran_dialog.dart';
import 'package:albay_1_pas_flutter/controllers/cart_controller.dart';
import 'package:albay_1_pas_flutter/models/cart_item_model.dart';
import 'package:albay_1_pas_flutter/models/makanan_model.dart';
import 'package:albay_1_pas_flutter/utils/currency_helper.dart';

class TransaksiController extends GetxController {
  late MakananModel makanan;

  final TextEditingController txtJumlah = TextEditingController(text: "1");
  final RxInt jumlah = 1.obs;

  final RxDouble subtotal = 0.0.obs;
  final RxDouble diskon = 0.0.obs;
  final RxDouble ppn = 0.0.obs;
  final RxDouble totalBayar = 0.0.obs;
  final RxBool sudahHitung = false.obs;

  @override
  void onInit() {
    super.onInit();
    makanan = Get.arguments as MakananModel;
  }

  double parseHarga(String hargaStr) => CurrencyHelper.parseHarga(hargaStr);

  String formatRupiah(num number) => CurrencyHelper.formatRupiah(number);

  void tambahJumlah() {
    jumlah.value++;
    txtJumlah.text = jumlah.value.toString();
    if (sudahHitung.value) {
      hitung();
    }
  }

  void kurangJumlah() {
    if (jumlah.value > 1) {
      jumlah.value--;
      txtJumlah.text = jumlah.value.toString();
      if (sudahHitung.value) {
        hitung();
      }
    }
  }

  void onJumlahChanged(String val) {
    final int? parsed = int.tryParse(val);
    if (parsed != null && parsed > 0) {
      jumlah.value = parsed;
      if (sudahHitung.value) {
        hitung();
      }
    }
  }

  void hitung() {
    int qty = int.tryParse(txtJumlah.text) ?? jumlah.value;
    if (qty <= 0) qty = 1;

    final double hargaMakanan = parseHarga(makanan.harga);
    subtotal.value = hargaMakanan * qty;
    diskon.value = subtotal.value * CartController.diskonRate;
    final double hargaSetelahDiskon = subtotal.value - diskon.value;
    ppn.value = hargaSetelahDiskon * CartController.ppnRate;
    totalBayar.value = hargaSetelahDiskon + ppn.value;
    sudahHitung.value = true;
  }

  void tambahKeCart() {
    final int? qty = int.tryParse(txtJumlah.text);
    if (qty == null || qty <= 0) {
      Get.snackbar(
        "Peringatan",
        "Jumlah makanan minimal harus 1!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }
    jumlah.value = qty;
    CartController.to.tambahPesanan(makanan, jumlah: qty);
  }

  void prosesBayar() {
    final int? qty = int.tryParse(txtJumlah.text);
    if (qty == null || qty <= 0) {
      Get.snackbar(
        "Peringatan",
        "Jumlah makanan minimal harus 1!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    jumlah.value = qty;
    hitung();

    tampilkanDialogKonfirmasi();
  }

  void tampilkanDialogKonfirmasi() {
    Get.defaultDialog(
      title: "Konfirmasi Pembelian",
      titleStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                makanan.gambarPath,
                width: 140,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 140,
                  height: 90,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.fastfood,
                    size: 40,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            makanan.namaMakanan,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text("Harga Satuan: ${formatRupiah(parseHarga(makanan.harga))}"),
          Text("Jumlah Makanan: ${jumlah.value} porsi"),
          const Divider(thickness: 1, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Harga (Subtotal):"),
              Text(
                formatRupiah(subtotal.value),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Diskon (10%):"),
              Text(
                "- ${formatRupiah(diskon.value)}",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("PPN (12%):"),
              Text(
                "+ ${formatRupiah(ppn.value)}",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Divider(thickness: 1, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Bayar:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                formatRupiah(totalBayar.value),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () {
          Get.back();
          final DateTime now = DateTime.now();
          final String nomorResi =
              "RESI-${now.year}${_twoDigits(now.month)}${_twoDigits(now.day)}-${now.millisecondsSinceEpoch.toString().substring(8)}";
          final String waktuTransaksi =
              "${_twoDigits(now.day)}/${_twoDigits(now.month)}/${now.year} ${_twoDigits(now.hour)}:${_twoDigits(now.minute)}";

          showResiPembayaranNotification(
            nomorResi: nomorResi,
            waktuTransaksi: waktuTransaksi,
            pesanan: [CartItemModel(makanan: makanan, jumlah: jumlah.value)],
            subtotal: formatRupiah(subtotal.value),
            diskon: formatRupiah(diskon.value),
            ppn: formatRupiah(ppn.value),
            totalBayar: formatRupiah(totalBayar.value),
          );
        },
        child: const Text("Selesai"),
      ),
      cancel: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => Get.back(),
        child: const Text("Tutup"),
      ),
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  @override
  void onClose() {
    txtJumlah.dispose();
    super.onClose();
  }
}
