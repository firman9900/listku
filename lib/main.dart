import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/splash_screen.dart';
import 'package:listku/utils/app_theme.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const ListKuApp());
}

class ListKuApp extends StatelessWidget {
  const ListKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShoppingProvider(),
      child: MaterialApp(
        title: 'ListKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}