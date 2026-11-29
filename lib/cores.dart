import 'package:flutter/material.dart';

/// Paleta neon do app Órbita.
class Cores {
  static const fundo = Color(0xFF14002E);
  static const fundoClaro = Color(0xFF260050);
  static const roxo = Color(0xFF7B2FF7);
  static const rosa = Color(0xFFFF2E93);
  static const ciano = Color(0xFF00E5FF);
  static const amarelo = Color(0xFFFFE600);
  static const verde = Color(0xFF39FF88);

  static const gradiente = LinearGradient(
    colors: [rosa, roxo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradienteCiano = LinearGradient(
    colors: [ciano, roxo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
