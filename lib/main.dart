import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'services/reptomon_scanner.dart';
import 'screens/splash_screen.dart';
import 'screens/dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const FriedasPlaceApp());
}

class FriedasPlaceApp extends StatelessWidget {
  const FriedasPlaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReptomonScanner(),
      child: MaterialApp(
        title: "Frieda's Place",
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFF1A2E1A),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF4CAF50),
            surface: Color(0xFF2A3E2A),
          ),
          fontFamily: '.SF Pro Display',
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/dashboard': (_) => const DashboardScreen(),
        },
      ),
    );
  }
}
