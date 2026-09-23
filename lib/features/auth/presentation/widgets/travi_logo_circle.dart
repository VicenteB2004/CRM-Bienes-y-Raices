import 'package:flutter/material.dart';

/// Isotipo oficial de Travi dentro de su contenedor circular blanco.
class TraviLogoCircle extends StatelessWidget {
  const TraviLogoCircle({super.key, this.size = 160});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Image.asset(
        'assets/icon/logoTravi.png',
        fit: BoxFit.contain,
      ),
    );
  }
}