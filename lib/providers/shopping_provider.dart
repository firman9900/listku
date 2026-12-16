import 'package:flutter/foundation.dart';
import 'package:listku/database/database_helper.dart';
import 'package:listku/models/shopping_item.dart';
import 'package:listku/models/shopping_list.dart';

class ShoppingProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper;

  ShoppingProvider({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  List<ShoppingList> _lists = [];
  List<ShoppingItem> _allItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ShoppingList> get allLists => List.unmodifiable(_lists);

  List<ShoppingList> get activeLists =>
      _lists.where((list) => !list.isCompleted).toList();

  List<ShoppingList> get completedLists =>
      _lists.where((list) => list.isCompleted).toList();

  List<ShoppingItem> get activeItems {
    final activeIds = activeLists
        .where((list) => list.id != null)
        .map((list) => list.id!)
        .toSet();
    return _allItems.where((item) => activeIds.contains(item.listId)).toList();
  }

  int get totalActiveListsCount => activeLists.length;
  int get totalActiveItemsCount => activeItems.length;
  int get boughtActiveItemsCount =>
      activeItems.where((item) => item.isBought).length;
  int get unboughtActiveItemsCount =>
      activeItems.where((item) => !item.isBought).length;

  int get totalActiveEstimatedCost =>
      activeItems.fold(0, (sum, item) => sum + item.estimatedSubtotal);

  int get totalActiveActualCost => activeItems
      .where((item) => item.isBought)
      .fold(0, (sum, item) => sum + item.actualSubtotal);

  List<ShoppingItem> itemsForList(int listId) {
    return _allItems.where((item) => item.listId == listId).toList();
  }

  ShoppingList? getListById(int listId) {
    for (final list in _lists) {
      if (list.id == listId) return list;
    }
    return null;
  }

  int itemCountForList(int listId) => itemsForList(listId).length;

  int boughtCountForList(int listId) =>
      itemsForList(listId).where((item) => item.isBought).length;

  int estimatedTotalForList(int listId) => itemsForList(listId)
      .fold(0, (sum, item) => sum + item.estimatedSubtotal);

  int actualTotalForList(int listId) => itemsForList(listId)
      .where((item) => item.isBought)
      .fold(0, (sum, item) => sum + item.actualSubtotal);

  int estimatedTotalForBoughtItems(Iterable<ShoppingList> lists) {
    final ids = lists
        .where((list) => list.id != null)
        .map((list) => list.id!)
        .toSet();
    return _allItems
        .where((item) => ids.contains(item.listId) && item.isBought)
        .fold(0, (sum, item) => sum + item.estimatedSubtotal);
  }

  int actualTotalForLists(Iterable<ShoppingList> lists) {
    final ids = lists
        .where((list) => list.id != null)
        .map((list) => list.id!)
        .toSet();
    return _allItems
        .where((item) => ids.contains(item.listId) && item.isBought)
        .fold(0, (sum, item) => sum + item.actualSubtotal);
  }

  Map<String, int> categorySpendingForLists(Iterable<ShoppingList> lists) {
    final ids = lists
        .where((list) => list.id != null)
        .map((list) => list.id!)
        .toSet();
    final Map<String, int> summary = {};
    for (final item in _allItems) {
      if (ids.contains(item.listId) && item.isBought) {
        summary[item.category] =
            (summary[item.category] ?? 0) + item.actualSubtotal;
      }
    }
    return summary;
  }

  Map<String, int> categorySpendingForCompletedLists() =>
      categorySpendingForLists(completedLists);

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final listMaps = await _dbHelper.getAllLists();
      final itemMaps = await _dbHelper.getAllItems();
      _lists = listMaps.map(ShoppingList.fromMap).toList();
      _allItems = itemMaps.map(ShoppingItem.fromMap).toList();
    } catch (e) {
      _errorMessage = 'Gagal memuat data dari database: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addShoppingList(String name) async {
    try {
      final newList = ShoppingList(
        name: name.trim(),
        createdAt: DateTime.now(),
        status: 'active',
      );
      final id = await _dbHelper.insertList(newList.toMap());
      _lists.insert(0, newList.copyWith(id: id));
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan daftar belanja: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateShoppingListName(ShoppingList list, String newName) async {
    if (list.id == null) return false;
    try {
      final updated = list.copyWith(name: newName.trim());
      await _dbHelper.updateList(list.id!, updated.toMap());
      final idx = _lists.indexWhere((e) => e.id == list.id);
      if (idx != -1) _lists[idx] = updated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah nama daftar: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> markListAsCompleted(ShoppingList list) async {
    if (list.id == null) return false;
    try {
      final updated = list.copyWith(status: 'completed');
      await _dbHelper.updateList(list.id!, updated.toMap());
      final idx = _lists.indexWhere((e) => e.id == list.id);
      if (idx != -1) _lists[idx] = updated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menandai daftar selesai: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteShoppingList(int listId) async {
    try {
      await _dbHelper.deleteList(listId);
      _lists.removeWhere((list) => list.id == listId);
      _allItems.removeWhere((item) => item.listId == listId);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus daftar belanja: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> addShoppingItem(ShoppingItem item) async {
    try {
      final id = await _dbHelper.insertItem(item.toMap());
      _allItems.insert(0, item.copyWith(id: id));
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan barang: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateShoppingItem(ShoppingItem item) async {
    if (item.id == null) return false;
    try {
      await _dbHelper.updateItem(item.id!, item.toMap());
      final idx = _allItems.indexWhere((e) => e.id == item.id);
      if (idx != -1) _allItems[idx] = item;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui barang: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleItemBought(
    ShoppingItem item, {
    required bool isBought,
    int? actualPrice,
  }) async {
    if (item.id == null) return false;
    try {
      final updated = item.copyWith(
        isBought: isBought,
        actualPrice: actualPrice ?? item.actualPrice,
      );
      await _dbHelper.updateItem(item.id!, updated.toMap());
      final idx = _allItems.indexWhere((e) => e.id == item.id);
      if (idx != -1) _allItems[idx] = updated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah status barang: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteShoppingItem(int itemId) async {
    try {
      await _dbHelper.deleteItem(itemId);
      _allItems.removeWhere((item) => item.id == itemId);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus barang: $e';
      notifyListeners();
      return false;
    }
  }
}