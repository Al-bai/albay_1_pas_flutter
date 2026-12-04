/// Helper untuk parsing string harga dan memformat angka ke format Rupiah.
class CurrencyHelper {
  CurrencyHelper._();

  static double parseHarga(String hargaStr) {
    final String clean = hargaStr.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  static String formatRupiah(num number) {
    final int intVal = number.round();
    final String str = intVal.toString();
    final String formatted = str.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }
}
