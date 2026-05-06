import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'hive/favorite_meal.dart';
import 'services/auth_service.dart';
import 'pages/login_page.dart';
import 'pages/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Hive
  await Hive.initFlutter();
  Hive.registerAdapter(FavoriteMealAdapter());
  await Hive.openBox<FavoriteMeal>('favorites');

  // Cek status login
  final loggedIn = await AuthService.isLoggedIn();

  runApp(ResepKuApp(isLoggedIn: loggedIn));
}

class ResepKuApp extends StatelessWidget {
  final bool isLoggedIn;
  const ResepKuApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ResepKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF4A623),
          primary: const Color(0xFFF4A623),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4A623),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: isLoggedIn ? const MainPage() : const LoginPage(),
    );
  }
}
