import 'package:flutter/material.dart';

/// NoverThinker Color Palette
/// Inspired by: Spotify (dark base + vibrant accents) + Soccer Manager 26 (professional)
class AppColors {
  // ============ BASE COLORS (Dark Theme) ============
  static const Color background = Color(0xFF000000); // Pure black like Spotify
  static const Color surface = Color(0xFF121212); // Card background
  static const Color surfaceVariant = Color(0xFF1E1E1E); // Elevated cards
  
  // ============ PRIMARY (Gold - NoverThinker Brand) ============
  static const Color primary = Color(0xFFFFD700); // Gold star
  static const Color primaryDark = Color(0xFFB8860B); // Darker gold
  static const Color primaryLight = Color(0xFFFFE55C); // Light gold
  
  // ============ ACCENT COLORS (Spotify-style vibrant) ============
  static const Color accentPink = Color(0xFFFF006E); // For cards
  static const Color accentPurple = Color(0xFF8B5CF6); // For cards
  static const Color accentTurquoise = Color(0xFF06B6D4); // For cards
  static const Color accentOrange = Color(0xFFFF8C00); // For highlights
  static const Color accentGreen = Color(0xFF10B981); // For success states
  
  // ============ TEXT COLORS ============
  static const Color textPrimary = Color(0xFFFFFFFF); // White
  static const Color textSecondary = Color(0xFFB3B3B3); // Gray
  static const Color textTertiary = Color(0xFF737373); // Darker gray
  static const Color textDisabled = Color(0xFF404040); // Very dark gray
  
  // ============ SEMANTIC COLORS ============
  static const Color success = Color(0xFF10B981); // Green
  static const Color warning = Color(0xFFFBBF24); // Yellow
  static const Color error = Color(0xFFEF4444); // Red
  static const Color info = Color(0xFF3B82F6); // Blue
  
  // ============ NOVA SCORE COLORS ============
  static const Color novaScoreExcellent = Color(0xFF10B981); // 90-100: Green
  static const Color novaScoreGood = Color(0xFF3B82F6); // 75-89: Blue
  static const Color novaScoreAverage = Color(0xFFFBBF24); // 60-74: Yellow
  static const Color novaScoreBelowAverage = Color(0xFFFF8C00); // 50-59: Orange
  static const Color novaScorePoor = Color(0xFFEF4444); // 0-49: Red
  
  // ============ POSITION BADGE COLORS ============
  static const Color positionGK = Color(0xFFFBBF24); // Yellow
  static const Color positionCB = Color(0xFF3B82F6); // Blue
  static const Color positionFB = Color(0xFF06B6D4); // Turquoise
  static const Color positionCM = Color(0xFF10B981); // Green
  static const Color positionCAM = Color(0xFF8B5CF6); // Purple
  static const Color positionW = Color(0xFFFF006E); // Pink
  static const Color positionST = Color(0xFFEF4444); // Red
  
  // ============ DIVIDERS & BORDERS ============
  static const Color divider = Color(0xFF2C2C2C);
  static const Color border = Color(0xFF3A3A3A);
  static const Color borderFocus = Color(0xFFFFD700); // Gold when focused
  
  // ============ UTILITY ============
  static const Color overlay = Color(0x80000000); // Black with 50% opacity
  static const Color shimmerBase = Color(0xFF2C2C2C);
  static const Color shimmerHighlight = Color(0xFF3A3A3A);
  
  // ============ GRADIENT HELPERS ============
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1E1E), Color(0xFF121212)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // ============ HELPER METHODS ============
  
  /// Get color based on NovaScore value
  static Color getNovaScoreColor(double score) {
    if (score >= 90) return novaScoreExcellent;
    if (score >= 75) return novaScoreGood;
    if (score >= 60) return novaScoreAverage;
    if (score >= 50) return novaScoreBelowAverage;
    return novaScorePoor;
  }
  
  /// Get color based on position
  static Color getPositionColor(String position) {
    switch (position.toUpperCase()) {
      case 'GK':
        return positionGK;
      case 'CB':
        return positionCB;
      case 'FB':
      case 'LB':
      case 'RB':
        return positionFB;
      case 'CM':
      case 'CDM':
        return positionCM;
      case 'CAM':
        return positionCAM;
      case 'W':
      case 'LW':
      case 'RW':
        return positionW;
      case 'ST':
      case 'CF':
        return positionST;
      default:
        return textSecondary;
    }
  }
}