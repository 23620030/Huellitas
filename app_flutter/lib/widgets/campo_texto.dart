
import 'package:flutter/material.dart';

class CampoTexto extends StatelessWidget {
  final String etiqueta;
  final TextEditingController controller;
  final IconData? icono;
  final bool ocultar;
  final TextInputType teclado;
  final String? textoAyuda;
  final int maxLineas;
  final bool habilitado;

  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.controller,
    this.icono,
    this.ocultar = false,
    this.teclado = TextInputType.text,
    this.textoAyuda,
    this.maxLineas = 1,
    this.habilitado = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: ocultar,
      keyboardType: teclado,
      maxLines: ocultar ? 1 : maxLineas,
      enabled: habilitado,
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: textoAyuda,
        prefixIcon: icono == null ? null : Icon(icono),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 1.8,
          ),
        ),
      ),
    );
  }
}
