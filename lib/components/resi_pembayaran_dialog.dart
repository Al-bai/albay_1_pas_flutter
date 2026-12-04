import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:albay_1_pas_flutter/models/cart_item_model.dart';
import 'package:albay_1_pas_flutter/utils/currency_helper.dart';

/// Memunculkan notifikasi resi pembayaran (banner notifikasi + dialog resi lengkap)
/// beserta daftar pesanan, harga, diskon 10%, dan PPN 12%.
void showResiPembayaranNotification({
  required String nomorResi,
  required String waktuTransaksi,
  required List<CartItemModel> pesanan,
  required String subtotal,
  required String diskon,
  required String ppn,
  required String totalBayar,
}) {
  Get.snackbar(
    "Notifikasi Resi Pembayaran",
    "No. Resi $nomorResi • Total Bayar: $totalBayar (Diskon 10% & PPN 12%)",
    snackPosition: SnackPosition.TOP,
    backgroundColor: Colors.green.shade700,
    colorText: Colors.white,
    icon: const Icon(Icons.receipt_long, color: Colors.white),
    margin: const EdgeInsets.all(12),
    borderRadius: 12,
    duration: const Duration(seconds: 4),
  );

  Get.dialog(
    ResiPembayaranDialog(
      nomorResi: nomorResi,
      waktuTransaksi: waktuTransaksi,
      pesanan: pesanan,
      subtotal: subtotal,
      diskon: diskon,
      ppn: ppn,
      totalBayar: totalBayar,
    ),
    barrierDismissible: true,
  );
}

/// Dialog resi pembayaran yang menampilkan rincian seluruh pesanan, harga,
/// diskon 10%, PPN 12%, dan total bayar.
class ResiPembayaranDialog extends StatelessWidget {
  final String nomorResi;
  final String waktuTransaksi;
  final List<CartItemModel> pesanan;
  final String subtotal;
  final String diskon;
  final String ppn;
  final String totalBayar;

  const ResiPembayaranDialog({
    super.key,
    required this.nomorResi,
    required this.waktuTransaksi,
    required this.pesanan,
    required this.subtotal,
    required this.diskon,
    required this.ppn,
    required this.totalBayar,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header status pembayaran berhasil
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green.shade600,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Resi Pembayaran",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Pembayaran Berhasil • LUNAS",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _buildMetaRow("No. Resi", nomorResi),
                    const SizedBox(height: 4),
                    _buildMetaRow("Waktu", waktuTransaksi),
                  ],
                ),
              ),
              const Divider(height: 18),
              const Text(
                "Daftar Pesanan",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...pesanan.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          "${item.makanan.namaMakanan} (${item.jumlah}× ${CurrencyHelper.formatRupiah(item.hargaSatuan)})",
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        CurrencyHelper.formatRupiah(item.subtotal),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 18),
              _buildSummaryRow("Harga (Subtotal)", subtotal),
              const SizedBox(height: 4),
              _buildSummaryRow(
                "Diskon (10%)",
                "- $diskon",
                valueColor: Colors.red.shade600,
              ),
              const SizedBox(height: 4),
              _buildSummaryRow("PPN (12%)", "+ $ppn"),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Bayar",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    totalBayar,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Get.back(),
                child: const Text(
                  "Tutup Resi",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
