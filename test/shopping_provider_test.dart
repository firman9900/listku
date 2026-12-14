import 'package:flutter_test/flutter_test.dart';
import 'package:listku/database/database_helper.dart';
import 'package:listku/models/shopping_item.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:sqflite/sqflite.dart';

class _FakeDatabaseHelper implements DatabaseHelper {
  final List<Map<String, dynamic>> _lists = [];
  final List<Map<String, dynamic>> _items = [];
  int _nextListId = 1;
  int _nextItemId = 1;
  bool shouldThrow = false;

  @override
  Future<Database> get database =>
      throw UnimplementedError('Tidak dipakai pada test in-memory');

  @override
  Future<int> insertList(Map<String, dynamic> row) async {
    if (shouldThrow) throw Exception('Simulasi error insertList');
    final id = _nextListId++;
    final copy = Map<String, dynamic>.from(row)..['id'] = id;
    _lists.insert(0, copy);
    return id;
  }

  @override
  Future<List<Map<String, dynamic>>> getAllLists() async {
    if (shouldThrow) throw Exception('Simulasi error getAllLists');
    return _lists.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<int> updateList(int id, Map<String, dynamic> row) async {
    if (shouldThrow) throw Exception('Simulasi error updateList');
    final idx = _lists.indexWhere((e) => e['id'] == id);
    if (idx == -1) return 0;
    _lists[idx] = Map<String, dynamic>.from(row)..['id'] = id;
    return 1;
  }

  @override
  Future<int> deleteList(int id) async {
    if (shouldThrow) throw Exception('Simulasi error deleteList');
    _lists.removeWhere((e) => e['id'] == id);
    _items.removeWhere((e) => e['list_id'] == id);
    return 1;
  }

  @override
  Future<int> insertItem(Map<String, dynamic> row) async {
    if (shouldThrow) throw Exception('Simulasi error insertItem');
    final id = _nextItemId++;
    final copy = Map<String, dynamic>.from(row)..['id'] = id;
    _items.insert(0, copy);
    return id;
  }

  @override
  Future<List<Map<String, dynamic>>> getItemsByListId(int listId) async {
    if (shouldThrow) throw Exception('Simulasi error getItemsByListId');
    return _items
        .where((e) => e['list_id'] == listId)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getAllItems() async {
    if (shouldThrow) throw Exception('Simulasi error getAllItems');
    return _items.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<int> updateItem(int id, Map<String, dynamic> row) async {
    if (shouldThrow) throw Exception('Simulasi error updateItem');
    final idx = _items.indexWhere((e) => e['id'] == id);
    if (idx == -1) return 0;
    _items[idx] = Map<String, dynamic>.from(row)..['id'] = id;
    return 1;
  }

  @override
  Future<int> deleteItem(int id) async {
    if (shouldThrow) throw Exception('Simulasi error deleteItem');
    _items.removeWhere((e) => e['id'] == id);
    return 1;
  }

  @override
  Future<void> closeDatabase() async {}
}

void main() {
  late _FakeDatabaseHelper fakeDb;
  late ShoppingProvider provider;

  setUp(() {
    fakeDb = _FakeDatabaseHelper();
    provider = ShoppingProvider(dbHelper: fakeDb);
  });

  group('ShoppingProvider CRUD & Statistik', () {
    test('tambah daftar, tambah barang, harga aktual, dan pindah ke riwayat',
        () async {
      final listAdded = await provider.addShoppingList('Belanja Harian');
      expect(listAdded, isTrue);
      expect(provider.totalActiveListsCount, 1);

      final list = provider.activeLists.first;
      expect(list.id, isNotNull);

      final item1Added = await provider.addShoppingItem(
        ShoppingItem(
          listId: list.id!,
          name: 'Beras 5 Kg',
          category: 'Makanan dan Minuman',
          quantity: 1,
          unit: 'Pack',
          estimatedPrice: 75000,
        ),
      );
      final item2Added = await provider.addShoppingItem(
        ShoppingItem(
          listId: list.id!,
          name: 'Minyak Goreng',
          category: 'Kebutuhan Dapur',
          quantity: 2,
          unit: 'Liter',
          estimatedPrice: 18000,
        ),
      );

      expect(item1Added, isTrue);
      expect(item2Added, isTrue);
      expect(provider.totalActiveItemsCount, 2);
      expect(provider.totalActiveEstimatedCost, 111000);
      expect(provider.unboughtActiveItemsCount, 2);

      final beras =
          provider.itemsForList(list.id!).firstWhere((e) => e.name == 'Beras 5 Kg');
      final toggled = await provider.toggleItemBought(
        beras,
        isBought: true,
        actualPrice: 72000,
      );

      expect(toggled, isTrue);
      expect(provider.boughtActiveItemsCount, 1);
      expect(provider.totalActiveActualCost, 72000);

      final updatedName =
          await provider.updateShoppingListName(list, 'Belanja Pasar');
      expect(updatedName, isTrue);
      expect(provider.activeLists.first.name, 'Belanja Pasar');

      final completed =
          await provider.markListAsCompleted(provider.activeLists.first);
      expect(completed, isTrue);
      expect(provider.totalActiveListsCount, 0);
      expect(provider.completedLists.length, 1);

      final categorySummary = provider.categorySpendingForCompletedLists();
      expect(categorySummary['Makanan dan Minuman'], 72000);
      expect(categorySummary.containsKey('Kebutuhan Dapur'), isFalse);
    });

    test('edit & hapus barang serta hapus daftar bekerja konsisten', () async {
      await provider.addShoppingList('Belanja Kos');
      final list = provider.activeLists.first;

      await provider.addShoppingItem(
        ShoppingItem(
          listId: list.id!,
          name: 'Sabun',
          category: 'Perlengkapan Mandi',
          quantity: 1,
          unit: 'Botol',
          estimatedPrice: 25000,
        ),
      );

      final sabun = provider.itemsForList(list.id!).first;
      final edited = await provider.updateShoppingItem(
        sabun.copyWith(quantity: 2, estimatedPrice: 24000),
      );
      expect(edited, isTrue);
      expect(provider.estimatedTotalForList(list.id!), 48000);

      final deletedItem = await provider.deleteShoppingItem(sabun.id!);
      expect(deletedItem, isTrue);
      expect(provider.itemCountForList(list.id!), 0);

      final deletedList = await provider.deleteShoppingList(list.id!);
      expect(deletedList, isTrue);
      expect(provider.activeLists, isEmpty);
    });

    test('loadData mencatat errorMessage saat database gagal diakses',
        () async {
      fakeDb.shouldThrow = true;
      await provider.loadData();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, contains('Gagal memuat data'));
    });
  });
}
