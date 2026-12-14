class AppConstants {
  AppConstants._();

  static const List<String> categories = [
    'Makanan dan Minuman',
    'Kebutuhan Dapur',
    'Perlengkapan Mandi',
    'Kebutuhan Rumah',
    'Kebutuhan Pribadi',
    'Lainnya',
  ];

  static const List<String> units = [
    'Buah',
    'Kg',
    'Gram',
    'Liter',
    'Bungkus',
    'Botol',
    'Pack',
    'Pcs',
  ];

  static String formatQuantity(double quantity) {
    if (quantity % 1 == 0) {
      return quantity.toInt().toString();
    }
    return quantity.toString();
  }
}