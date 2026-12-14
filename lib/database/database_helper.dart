import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  static const String _databaseName = 'listku.db';
  static const int _databaseVersion = 1;

  static const String tableLists = 'shopping_lists';
  static const String tableItems = 'shopping_items';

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
    final db = await database;
    return db.insert(
      tableLists,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAllLists() async {
    final db = await database;
    return db.query(
      tableLists,
      orderBy: 'created_at DESC',
    );
  }

  Future<int> updateList(int id, Map<String, dynamic> row) async {
    final db = await database;
    return db.update(
      tableLists,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteList(int id) async {
    final db = await database;
    return db.delete(
      tableLists,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CRUD TABEL shopping_items ====================

  Future<int> insertItem(Map<String, dynamic> row) async {
    final db = await database;
    return db.insert(
      tableItems,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getItemsByListId(int listId) async {
    final db = await database;
    return db.query(
      tableItems,
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllItems() async {
    final db = await database;
    return db.query(tableItems, orderBy: 'id DESC');
  }

  Future<int> updateItem(int id, Map<String, dynamic> row) async {
    final db = await database;
    return db.update(
      tableItems,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return db.delete(
      tableItems,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}