import 'package:flutter_test/flutter_test.dart';
import 'package:listku/main.dart';

void main() {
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