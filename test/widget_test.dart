import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:listku/main.dart';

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

    expect(find.text('Daftar Belanja'), findsWidgets);
    expect(find.text('Riwayat'), findsOneWidget);
  });
}