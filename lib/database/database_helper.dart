import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  static const String _databaseName = 'listku.db';
  static const int _databaseVersion = 1;

  static const String tableLists = 'shopping_lists';
  static const String tableItems = 'shopping_items';

  final _WebLocalStore _webStore = _WebLocalStore();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  // Mengaktifkan dukungan foreign key di SQLite agar ON DELETE CASCADE berjalan
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableLists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        list_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        estimated_price INTEGER NOT NULL,
        actual_price INTEGER NOT NULL,
        is_bought INTEGER NOT NULL,
        FOREIGN KEY (list_id) REFERENCES $tableLists (id) ON DELETE CASCADE
      )
    ''');
  }

  // ==================== CRUD TABEL shopping_lists ====================

  Future<int> insertList(Map<String, dynamic> row) async {
    if (kIsWeb) return _webStore.insertList(row);
    final db = await database;
    return db.insert(
      tableLists,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAllLists() async {
    if (kIsWeb) return _webStore.getAllLists();
    final db = await database;
    return db.query(
      tableLists,
      orderBy: 'created_at DESC',
    );
  }

  Future<int> updateList(int id, Map<String, dynamic> row) async {
    if (kIsWeb) return _webStore.updateList(id, row);
    final db = await database;
    return db.update(
      tableLists,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteList(int id) async {
    if (kIsWeb) return _webStore.deleteList(id);
    final db = await database;
    return db.delete(
      tableLists,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CRUD TABEL shopping_items ====================

  Future<int> insertItem(Map<String, dynamic> row) async {
    if (kIsWeb) return _webStore.insertItem(row);
    final db = await database;
    return db.insert(
      tableItems,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getItemsByListId(int listId) async {
    if (kIsWeb) return _webStore.getItemsByListId(listId);
    final db = await database;
    return db.query(
      tableItems,
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllItems() async {
    if (kIsWeb) return _webStore.getAllItems();
    final db = await database;
    return db.query(tableItems, orderBy: 'id DESC');
  }

  Future<int> updateItem(int id, Map<String, dynamic> row) async {
    if (kIsWeb) return _webStore.updateItem(id, row);
    final db = await database;
    return db.update(
      tableItems,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteItem(int id) async {
    if (kIsWeb) return _webStore.deleteItem(id);
    final db = await database;
    return db.delete(
      tableItems,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    if (kIsWeb) return;
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}

/// Penyimpanan cadangan berbasis SharedPreferences (localStorage) saat
/// aplikasi dijalankan di browser Web pada laptop, karena sqflite bawaan
/// hanya berjalan secara native di Android dan iOS.
class _WebLocalStore {
  static const String _listsKey = 'listku_web_lists';
  static const String _itemsKey = 'listku_web_items';
  static const String _nextListIdKey = 'listku_web_next_list_id';
  static const String _nextItemIdKey = 'listku_web_next_item_id';

  Future<List<Map<String, dynamic>>> _readTable(
    SharedPreferences prefs,
    String key,
  ) async {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> _writeTable(
    SharedPreferences prefs,
    String key,
    List<Map<String, dynamic>> rows,
  ) async {
    await prefs.setString(key, jsonEncode(rows));
  }

  Future<int> insertList(Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final lists = await _readTable(prefs, _listsKey);

    final int id;
    if (row['id'] is int) {
      id = row['id'] as int;
      lists.removeWhere((e) => e['id'] == id);
    } else {
      id = prefs.getInt(_nextListIdKey) ?? 1;
      await prefs.setInt(_nextListIdKey, id + 1);
    }

    lists.add(Map<String, dynamic>.from(row)..['id'] = id);
    await _writeTable(prefs, _listsKey, lists);
    return id;
  }

  Future<List<Map<String, dynamic>>> getAllLists() async {
    final prefs = await SharedPreferences.getInstance();
    final lists = await _readTable(prefs, _listsKey);
    lists.sort(
      (a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String),
    );
    return lists;
  }

  Future<int> updateList(int id, Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final lists = await _readTable(prefs, _listsKey);
    final idx = lists.indexWhere((e) => e['id'] == id);
    if (idx == -1) return 0;

    lists[idx] = Map<String, dynamic>.from(row)..['id'] = id;
    await _writeTable(prefs, _listsKey, lists);
    return 1;
  }

  Future<int> deleteList(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final lists = await _readTable(prefs, _listsKey);
    final before = lists.length;
    lists.removeWhere((e) => e['id'] == id);
    await _writeTable(prefs, _listsKey, lists);

    final items = await _readTable(prefs, _itemsKey);
    items.removeWhere((e) => e['list_id'] == id);
    await _writeTable(prefs, _itemsKey, items);

    return before - lists.length;
  }

  Future<int> insertItem(Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readTable(prefs, _itemsKey);

    final int id;
    if (row['id'] is int) {
      id = row['id'] as int;
      items.removeWhere((e) => e['id'] == id);
    } else {
      id = prefs.getInt(_nextItemIdKey) ?? 1;
      await prefs.setInt(_nextItemIdKey, id + 1);
    }

    items.add(Map<String, dynamic>.from(row)..['id'] = id);
    await _writeTable(prefs, _itemsKey, items);
    return id;
  }

  Future<List<Map<String, dynamic>>> getItemsByListId(int listId) async {
    final all = await getAllItems();
    return all.where((e) => e['list_id'] == listId).toList();
  }

  Future<List<Map<String, dynamic>>> getAllItems() async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readTable(prefs, _itemsKey);
    items.sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));
    return items;
  }

  Future<int> updateItem(int id, Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readTable(prefs, _itemsKey);
    final idx = items.indexWhere((e) => e['id'] == id);
    if (idx == -1) return 0;

    items[idx] = Map<String, dynamic>.from(row)..['id'] = id;
    await _writeTable(prefs, _itemsKey, items);
    return 1;
  }

  Future<int> deleteItem(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await _readTable(prefs, _itemsKey);
    final before = items.length;
    items.removeWhere((e) => e['id'] == id);
    await _writeTable(prefs, _itemsKey, items);
    return before - items.length;
  }
}
