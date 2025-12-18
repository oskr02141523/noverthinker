import 'package:flutter/material.dart';
import 'dark_theme.dart';

/// App Theme Configuration
/// Provides centralized theme access
class AppTheme {
  /// Dark theme (default)
  static ThemeData get darkTheme => getDarkTheme();
  
  // Future: Add light theme if needed
  // static ThemeData get lightTheme => getLightTheme();
}