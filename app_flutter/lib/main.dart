import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/session_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HuellitasApp());
}

class HuellitasApp extends StatelessWidget {
  const HuellitasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionProvider(),
      child: MaterialApp(
        title: 'Huellitas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,

          
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8064A8),
            primary: const Color(0xFF8064A8),
            secondary: const Color(0xFFE7B9C7),
            surface: const Color(0xFFF9F6FC),
          ),
          scaffoldBackgroundColor: const Color(0xFFF9F6FC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF9F6FC),
            centerTitle: false,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: Consumer<SessionProvider>(
          builder: (context, session, _) =>
              session.isLoggedIn ? const HomeScreen() : const LoginScreen(),
        ),
      ),
    );
  }
}
