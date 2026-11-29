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
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      obscureText: ocultar,
      keyboardType: teclado,
      style: TextStyle(
        color: colores.onSurface,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: etiqueta,
        labelStyle: TextStyle(
          color: colores.primary,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: icono == null
            ? null
            : Icon(
                icono,
                color: colores.primary,
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colores.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: colores.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: colores.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
