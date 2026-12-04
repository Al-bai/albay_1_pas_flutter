import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:albay_1_pas_flutter/components/cart_card.dart';
import 'package:albay_1_pas_flutter/controllers/cart_controller.dart';
import 'package:albay_1_pas_flutter/controllers/list_makanan_controller.dart';
import 'package:albay_1_pas_flutter/routes.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final controller = Get.put(ListMakananController());
  final cartController = CartController.to;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Home Page",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Obx(
            () => IconButton(
              tooltip: "Buka Cart",
              onPressed: () => Get.toNamed(Routes.cart),
              icon: Badge(
                isLabelVisible: cartController.totalItem > 0,
                label: Text("${cartController.totalItem}"),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                "Daftar Menu",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 270,
              child: Obx(
                () => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  itemCount: controller.dataMakanan.length,
                  itemBuilder: (context, index) {
                    final makanan = controller.dataMakanan[index];

                    return SizedBox(
                      width: 175,
                      child: Card(
                        margin: const EdgeInsets.only(right: 12),
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          onTap: () => Get.toNamed(
                            Routes.detail_makanan,
                            arguments: makanan,
                          ),
                          onLongPress: () {
                            Get.defaultDialog(
                              title: "Hapus Item",
                              middleText: "Hapus ${makanan.namaMakanan}?",
                              textConfirm: "Ya",
                              confirmTextColor: Colors.white,
                              cancel: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.greenAccent,
                                ),
                                onPressed: () => Get.back(),
                                child: const Text(
                                  "Batal",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              buttonColor: Colors.redAccent,
                              onConfirm: () {
                                controller.dataMakanan.removeAt(index);
                                Get.back();
                                Get.snackbar(
                                  "Terhapus",
                                  "${makanan.namaMakanan} berhasil dihapus",
                                  snackPosition: SnackPosition.BOTTOM,
                                  duration: const Duration(seconds: 2),
                                );
                              },
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Image.asset(
                                  makanan.gambarPath,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        color: Colors.grey.shade200,
                                        child: const Center(
                                          child: Icon(
                                            Icons.fastfood,
                                            size: 36,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      makanan.namaMakanan,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Rp ${makanan.harga}",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 32,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blueAccent,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        onPressed: () =>
                                            cartController.tambahPesanan(
                                              makanan,
                                            ),
                                        icon: const Icon(
                                          Icons.add_shopping_cart,
                                          size: 15,
                                        ),
                                        label: const Text(
                                          "Tambah",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 4, 12, 20),
              child: CartCard(),
            ),
          ],
        ),
      ),
    );
  }
}
