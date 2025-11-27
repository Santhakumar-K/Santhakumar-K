import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color teal = Color(0xFF0891B2);
  static const Color navy = Color(0xFF1E3A8A);
  static const Color green = Color(0xFF10B981);
  static const Color midnight = Color(0xFF0F172A);
  static const Color surface = Color(0xFFF4F7FB);

  static const List<Color> splashGradient = [
    Color(0xFF031633),
    Color(0xFF062855),
    Color(0xFF0A3A73),
  ];

  static const LinearGradient heroGlowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromARGB(255, 14, 165, 233),
      teal,
      green,
    ],
  );
}
