
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/session_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme/huellitas_theme.dart';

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
        theme: HuellitasTheme.obtenerTema(),
        home: Consumer<SessionProvider>(
          builder: (context, session, _) =>
              session.isLoggedIn ? const HomeScreen() : const LoginScreen(),
        ),
      ),
    );
  }
}
