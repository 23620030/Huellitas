
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionProvider extends ChangeNotifier {
  String? token;
  String? nombre;
  String? correo;
  String? rol;

  bool get isLoggedIn => token != null;

  Future<void> iniciarSesion(Map<String, dynamic> data) async {
    token = data['token'];
    nombre = data['usuario']['nombre'];
    correo = data['usuario']['correo'];
    rol = data['usuario']['rol'];

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', token!);
    await prefs.setString('nombre', nombre ?? '');
    await prefs.setString('correo', correo ?? '');
    await prefs.setString('rol', rol ?? 'adoptante');

    notifyListeners();
  }

  Future<void> cerrarSesion() async {
    token = null;
    nombre = null;
    correo = null;
    rol = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('nombre');
    await prefs.remove('correo');
    await prefs.remove('rol');

    notifyListeners();
  }
}
