import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:albay_1_pas_flutter/components/primaryButton.dart';
import 'package:albay_1_pas_flutter/controllers/cart_controller.dart';
import 'package:albay_1_pas_flutter/models/cart_item_model.dart';
import 'package:albay_1_pas_flutter/utils/currency_helper.dart';

/// Card Cart yang menampung seluruh pesanan beserta rincian harga,
/// diskon 10%, PPN 12%, dan tombol bayar untuk memunculkan resi pembayaran.
class CartCard extends StatelessWidget {
  const CartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = CartController.to;

    return Obx(() {
      final bool isEmpty = cartController.items.isEmpty;

      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.blue.shade100),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Cart
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.shopping_cart,
                      color: Colors.blue.shade700,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Cart Pesanan",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isEmpty
                              ? "Belum ada pesanan"
                              : "${cartController.totalItem} porsi (${cartController.items.length} menu)",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isEmpty)
                    TextButton.icon(
                      onPressed: cartController.kosongkanCart,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                      label: const Text(
                        "Kosongkan",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 22),

              if (isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 42,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Cart masih kosong.\nPilih menu di atas untuk menambahkan pesanan.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // Daftar seluruh item pesanan
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cartController.items.length,
                  separatorBuilder: (_, _) => const Divider(height: 16),
                  itemBuilder: (context, index) {
                    final CartItemModel item = cartController.items[index];
                    return _CartItemTile(
                      item: item,
                      onKurang: () => cartController.kurangJumlahItem(index),
                      onTambah: () => cartController.tambahJumlahItem(index),
                      onHapus: () => cartController.hapusItem(index),
                    );
                  },
                ),
                const Divider(height: 24),

                // Ringkasan Harga, Diskon 10%, PPN 12%, Total Bayar
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildPriceRow(
                        "Harga Pesanan",
                        CurrencyHelper.formatRupiah(cartController.subtotal),
                      ),
                      const SizedBox(height: 6),
                      _buildPriceRow(
                        "Diskon (10%)",
                        "- ${CurrencyHelper.formatRupiah(cartController.diskon)}",
                        valueColor: Colors.red.shade600,
                      ),
                      const SizedBox(height: 6),
                      _buildPriceRow(
                        "PPN (12%)",
                        "+ ${CurrencyHelper.formatRupiah(cartController.ppn)}",
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Bayar",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            CurrencyHelper.formatRupiah(
                              cartController.totalBayar,
                            ),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                PrimaryButton(
                  text: "Bayar Sekarang",
                  onPressed: cartController.bayarSemuaPesanan,
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPriceRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onKurang;
  final VoidCallback onTambah;
  final VoidCallback onHapus;

  const _CartItemTile({
    required this.item,
    required this.onKurang,
    required this.onTambah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            item.makanan.gambarPath,
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 52,
              height: 52,
              color: Colors.grey.shade200,
              child: const Icon(Icons.fastfood, size: 24, color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.makanan.namaMakanan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "${CurrencyHelper.formatRupiah(item.hargaSatuan)} × ${item.jumlah}",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              Text(
                CurrencyHelper.formatRupiah(item.subtotal),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onKurang,
              icon: const Icon(Icons.remove_circle_outline, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            ),
            Text(
              "${item.jumlah}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: onTambah,
              icon: const Icon(Icons.add_circle_outline, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            ),
            IconButton(
              onPressed: onHapus,
              icon: const Icon(
                Icons.close,
                size: 18,
                color: Colors.redAccent,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            ),
          ],
        ),
      ],
    );
  }
}
