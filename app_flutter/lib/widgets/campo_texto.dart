import 'package:flutter/material.dart';

class CampoTexto extends StatelessWidget {
  final String etiqueta;
  final TextEditingController controller;
  final IconData? icono;
  final bool ocultar;
  final TextInputType teclado;

  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.controller,
    this.icono,
    this.ocultar = false,
    this.teclado = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    obscureText: ocultar,
    keyboardType: teclado,
    decoration: InputDecoration(
      labelText: etiqueta,
      prefixIcon: icono == null ? null : Icon(icono),
    ),
  );
}
