// lib/core/constants.dart
import 'package:flutter/material.dart';

class AppConstants {
  // ⚠️ Android emulator  → 10.0.2.2
  // iOS simulator        → localhost
  // Real device          → your PC's LAN IP e.g. 192.168.1.10
  static const String baseUrl = 'http://192.168.1.7:3000/api';
}

class AppColors {
  static const primary   = Color(0xFF7C3AED); // purple
  static const secondary = Color(0xFFF59E0B); // gold/amber
  static const bg        = Color(0xFFF5F3FF);
  static const card      = Colors.white;
  static const danger    = Color(0xFFEF4444);
  static const success   = Color(0xFF10B981);
  static const textDark  = Color(0xFF1E1B2E);
  static const textGrey  = Color(0xFF6B7280);

  static const List<Color> moduleColors = [
    Color(0xFF7C3AED), // bags       - purple
    Color(0xFFDB2777), // diamonds   - pink
    Color(0xFF0891B2), // repairing  - cyan
    Color(0xFF059669), // filling    - green
    Color(0xFFF59E0B), // polishing  - amber
    Color(0xFFDC2626), // setting    - red
    Color(0xFF2563EB), // emp        - blue
    Color(0xFF7C3AED), // client     - indigo
    Color(0xFF0D9488), // products   - teal
  ];
}
