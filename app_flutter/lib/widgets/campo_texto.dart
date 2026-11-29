import 'package:flutter/material.dart';

class CampoTexto extends StatefulWidget {
  final String etiqueta;
  final String? placeholder;
  final TextEditingController controller;
  final IconData? icono;
  final bool ocultar;
  final TextInputType teclado;

  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.controller,
    this.placeholder,
    this.icono,
    this.ocultar = false,
    this.teclado = TextInputType.text,
  });

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  bool mostrarPassword = false;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.etiqueta,
          style: TextStyle(
            color: colores.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          obscureText: widget.ocultar && !mostrarPassword,
          keyboardType: widget.teclado,
          style: TextStyle(
            color: colores.onSurface,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: TextStyle(
              color: colores.onSurfaceVariant,
              fontSize: 14,
            ),
            prefixIcon: widget.icono == null
                ? null
                : Icon(widget.icono, color: colores.primary),
            suffixIcon: widget.ocultar
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        mostrarPassword = !mostrarPassword;
                      });
                    },
                    icon: Icon(
                      mostrarPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  )
                : null,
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
        ),
      ],
    );
  }
}
