import 'package:albay_1_pas_flutter/models/makanan_model.dart';
import 'package:albay_1_pas_flutter/utils/currency_helper.dart';

/// Model item pesanan yang tersimpan di dalam cart.
class CartItemModel {
  final MakananModel makanan;
  int jumlah;

  CartItemModel({
    required this.makanan,
    this.jumlah = 1,
  });

  double get hargaSatuan => CurrencyHelper.parseHarga(makanan.harga);

  double get subtotal => hargaSatuan * jumlah;
}
