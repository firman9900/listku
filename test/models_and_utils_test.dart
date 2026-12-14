import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:listku/models/shopping_item.dart';
import 'package:listku/models/shopping_list.dart';
import 'package:listku/services/currency_formatter.dart';
import 'package:listku/utils/app_constants.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('Model ShoppingList', () {
    test('toMap, fromMap, copyWith, dan isCompleted bekerja sesuai harapan',
        () {
      final now = DateTime(2026, 12, 14, 10, 30);
      final list = ShoppingList(
        id: 1,
        name: 'Belanja Mingguan',
        createdAt: now,
        status: 'active',
      );

      expect(list.isCompleted, isFalse);

      final map = list.toMap();
      expect(map['id'], 1);
      expect(map['name'], 'Belanja Mingguan');
      expect(map['status'], 'active');

      final parsed = ShoppingList.fromMap(map);
      expect(parsed.id, 1);
      expect(parsed.name, 'Belanja Mingguan');
      expect(parsed.createdAt, now);
      expect(parsed.isCompleted, isFalse);

      final completed = parsed.copyWith(status: 'completed');
      expect(completed.isCompleted, isTrue);
      expect(completed.name, 'Belanja Mingguan');
    });
  });

  group('Model ShoppingItem', () {
    test('menghitung subtotal estimasi/aktual dan konversi map dengan benar',
        () {
      const item = ShoppingItem(
        id: 5,
        listId: 1,
        name: 'Minyak Goreng',
        category: 'Kebutuhan Dapur',
        quantity: 2.5,
        unit: 'Liter',
        estimatedPrice: 18000,
        actualPrice: 17500,
        isBought: true,
      );

      expect(item.estimatedSubtotal, 45000);
      expect(item.actualSubtotal, 43750);
      expect(item.formattedQuantity, '2.5');

      final map = item.toMap();
      expect(map['is_bought'], 1);
      expect(map['list_id'], 1);

      final parsed = ShoppingItem.fromMap(map);
      expect(parsed.name, 'Minyak Goreng');
      expect(parsed.quantity, 2.5);
      expect(parsed.isBought, isTrue);
      expect(parsed.actualSubtotal, 43750);

      final edited = parsed.copyWith(quantity: 3.0, isBought: false);
      expect(edited.formattedQuantity, '3');
      expect(edited.estimatedSubtotal, 54000);
      expect(edited.isBought, isFalse);
    });
  });

  group('CurrencyFormatter & AppConstants', () {
    test('formatRupiah, formatDate, dan formatQuantity menghasilkan format tepat',
        () {
      expect(CurrencyFormatter.formatRupiah(0), 'Rp 0');
      expect(CurrencyFormatter.formatRupiah(75000), 'Rp 75.000');

      final date = DateTime(2026, 12, 14);
      expect(CurrencyFormatter.formatDate(date), '14 Des 2026');

      expect(AppConstants.formatQuantity(2.0), '2');
      expect(AppConstants.formatQuantity(1.5), '1.5');
      expect(AppConstants.categories.length, 6);
      expect(AppConstants.units.isNotEmpty, isTrue);
    });
  });
}
