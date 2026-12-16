import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:listku/database/database_helper.dart';
import 'package:listku/main.dart';
import 'package:listku/models/shopping_item.dart';
import 'package:listku/models/shopping_list.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/add_item_screen.dart';
import 'package:listku/screens/dashboard_screen.dart';
import 'package:listku/screens/shopping_detail_screen.dart';
import 'package:listku/screens/statistics_screen.dart';
import 'package:listku/utils/app_theme.dart';
import 'package:listku/widgets/dashboard_sky_background.dart';
import 'package:listku/widgets/spending_chart_card.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

class _WidgetFakeDb implements DatabaseHelper {
  final List<Map<String, dynamic>> _lists = [];
  final List<Map<String, dynamic>> _items = [];
  int _nextListId = 1;
  int _nextItemId = 1;

  @override
  Future<Database> get database => throw UnimplementedError();

  @override
  Future<int> insertList(Map<String, dynamic> row) async {
    final id = _nextListId++;
    _lists.insert(0, Map<String, dynamic>.from(row)..['id'] = id);
    return id;
  }

  @override
  Future<List<Map<String, dynamic>>> getAllLists() async =>
      _lists.map((e) => Map<String, dynamic>.from(e)).toList();

  @override
  Future<int> updateList(int id, Map<String, dynamic> row) async => 1;

  @override
  Future<int> deleteList(int id) async => 1;

  @override
  Future<int> insertItem(Map<String, dynamic> row) async {
    final id = _nextItemId++;
    _items.insert(0, Map<String, dynamic>.from(row)..['id'] = id);
    return id;
  }

  @override
  Future<List<Map<String, dynamic>>> getItemsByListId(int listId) async => [];

  @override
  Future<List<Map<String, dynamic>>> getAllItems() async =>
      _items.map((e) => Map<String, dynamic>.from(e)).toList();

  @override
  Future<int> updateItem(int id, Map<String, dynamic> row) async => 1;

  @override
  Future<int> deleteItem(int id) async => 1;

  @override
  Future<void> closeDatabase() async {}
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('SplashScreen tampil lalu berpindah ke MainScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ListKuApp());

    expect(find.text('ListKu'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Statistik'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
  });

  testWidgets('DashboardScreen bisa membuat daftar belanja baru via dialog',
      (WidgetTester tester) async {
    final provider = ShoppingProvider(dbHelper: _WidgetFakeDb());
    await provider.loadData();

    await tester.pumpWidget(
      ChangeNotifierProvider<ShoppingProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: DashboardScreen(onOpenListsTab: () {}),
        ),
      ),
    );

    expect(find.text('Belum ada daftar belanja aktif.'), findsOneWidget);

    await tester.tap(find.text('Buat Daftar Belanja Baru'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Belanja Akhir Pekan');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Belanja Akhir Pekan'), findsOneWidget);
    expect(provider.totalActiveListsCount, 1);
  });

  testWidgets('ListFormDialog menyediakan opsi cepat Harian, Mingguan, Bulanan',
      (WidgetTester tester) async {
    final provider = ShoppingProvider(dbHelper: _WidgetFakeDb());
    await provider.loadData();

    await tester.pumpWidget(
      ChangeNotifierProvider<ShoppingProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: DashboardScreen(onOpenListsTab: () {}),
        ),
      ),
    );

    await tester.tap(find.text('Buat Daftar Belanja Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Belanja Harian'), findsWidgets);
    expect(find.text('Belanja Mingguan'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsOneWidget);

    await tester.tap(find.text('Belanja Bulanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Belanja Bulanan'), findsOneWidget);
    expect(provider.activeLists.first.name, 'Belanja Bulanan');
  });

  testWidgets('ShoppingDetailScreen mendukung pencarian dan filter status',
      (WidgetTester tester) async {
    final provider = ShoppingProvider(dbHelper: _WidgetFakeDb());
    await provider.addShoppingList('Belanja Dapur');
    final ShoppingList list = provider.activeLists.first;

    await provider.addShoppingItem(
      ShoppingItem(
        listId: list.id!,
        name: 'Gula Pasir',
        category: 'Kebutuhan Dapur',
        quantity: 1,
        unit: 'Kg',
        estimatedPrice: 17000,
        actualPrice: 17000,
        isBought: true,
      ),
    );
    await provider.addShoppingItem(
      ShoppingItem(
        listId: list.id!,
        name: 'Kopi Bubuk',
        category: 'Makanan dan Minuman',
        quantity: 1,
        unit: 'Bungkus',
        estimatedPrice: 22000,
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<ShoppingProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: ShoppingDetailScreen(shoppingList: list),
        ),
      ),
    );

    expect(find.text('Gula Pasir'), findsOneWidget);
    expect(find.text('Kopi Bubuk'), findsOneWidget);

    await tester.tap(find.text('Belum Dibeli'));
    await tester.pumpAndSettle();

    expect(find.text('Gula Pasir'), findsNothing);
    expect(find.text('Kopi Bubuk'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'TidakAda');
    await tester.pumpAndSettle();

    expect(find.text('Barang Tidak Ditemukan'), findsOneWidget);
    expect(find.text('Reset Filter'), findsOneWidget);
  });

  testWidgets('SpendingChartCard menampilkan PieChart dan legenda kategori',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: SpendingChartCard(
              categoryTotals: {
                'Makanan dan Minuman': 75000,
                'Kebutuhan Dapur': 25000,
              },
              totalSpent: 100000,
              listCount: 2,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(PieChart), findsOneWidget);
    expect(find.text('Makanan dan Minuman'), findsOneWidget);
    expect(find.text('75.0%'), findsOneWidget);
    expect(find.text('Rp 100.000'), findsOneWidget);
  });

  testWidgets('DashboardScreen menampilkan suasana siang dan malam sesuai jam',
      (WidgetTester tester) async {
    final provider = ShoppingProvider(dbHelper: _WidgetFakeDb());
    await provider.loadData();

    await tester.pumpWidget(
      ChangeNotifierProvider<ShoppingProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: DashboardScreen(
            onOpenListsTab: () {},
            currentTime: DateTime(2026, 12, 14, 12, 30),
          ),
        ),
      ),
    );

    expect(find.text('Selamat Siang!'), findsOneWidget);
    expect(find.text('Suasana Siang'), findsOneWidget);
    expect(find.byType(DashboardSkyBackground), findsOneWidget);

    await tester.tap(find.text('Suasana Siang'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Malam!'), findsOneWidget);
    expect(find.text('Suasana Malam'), findsOneWidget);
  });

  testWidgets('AddItemScreen mengizinkan harga opsional & Simpan Tambah Lagi',
      (WidgetTester tester) async {
    final provider = ShoppingProvider(dbHelper: _WidgetFakeDb());
    await provider.addShoppingList('Belanja Harian');
    final listId = provider.activeLists.first.id!;

    await tester.pumpWidget(
      ChangeNotifierProvider<ShoppingProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: AddItemScreen(listId: listId),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Garam Dapur');
    await tester.tap(find.text('Simpan & Tambah Lagi'));
    await tester.pumpAndSettle();

    expect(provider.itemsForList(listId).length, 1);
    expect(provider.itemsForList(listId).first.name, 'Garam Dapur');
    expect(provider.itemsForList(listId).first.estimatedPrice, 0);
  });

  testWidgets('StatisticsScreen menampilkan perbandingan dan grafik fl_chart',
      (WidgetTester tester) async {
    final provider = ShoppingProvider(dbHelper: _WidgetFakeDb());
    await provider.addShoppingList('Belanja Mingguan');
    final list = provider.activeLists.first;

    await provider.addShoppingItem(
      ShoppingItem(
        listId: list.id!,
        name: 'Ayam Fillet',
        category: 'Makanan dan Minuman',
        quantity: 1,
        unit: 'Kg',
        estimatedPrice: 55000,
        actualPrice: 50000,
        isBought: true,
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<ShoppingProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const StatisticsScreen(),
        ),
      ),
    );

    expect(find.text('Statistik Belanja'), findsOneWidget);
    expect(find.text('Lebih Hemat'), findsOneWidget);
    expect(find.text('Rp 5.000'), findsOneWidget);
    expect(find.byType(PieChart), findsOneWidget);
  });
}
