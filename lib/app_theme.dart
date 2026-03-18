import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0A0A0A);
  static const card = Color(0xFF111111);
  static const cardDark = Color(0xFF0D0D0D);
  static const border = Color(0xFF1F1F1F);
  static const border2 = Color(0xFF2A2A2A);
  static const orange = Color(0xFFFF6B35);
  static const red = Color(0xFFE63946);
  static const gold = Color(0xFFFFD700);
  static const green = Color(0xFF4CAF50);
  static const teal = Color(0xFF2A9D8F);
  static const grey = Color(0xFF555555);
  static const greyLight = Color(0xFF888888);
  static const inputBg = Color(0xFF1A1A1A);
}

class AppStyles {
  static BoxDecoration card = BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.border),
  );

  static BoxDecoration cardSmall = BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.border),
  );

  static LinearGradient primaryGradient = const LinearGradient(
    colors: [AppColors.orange, AppColors.red],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration primaryButton = BoxDecoration(
    gradient: primaryGradient,
    borderRadius: BorderRadius.circular(14),
    boxShadow: [
      BoxShadow(
        color: AppColors.orange.withValues(alpha: 0.3),
        blurRadius: 12,
        offset: const Offset(0, 4),
      )
    ],
  );

  static InputDecoration inputDecoration(String hint, {String? label}) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      hintStyle: const TextStyle(color: AppColors.border2),
      labelStyle: const TextStyle(color: AppColors.greyLight, fontSize: 12),
      filled: true,
      fillColor: AppColors.inputBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.orange),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.red),
      ),
    );
  }
}

// Niveles de usuario
class UserLevel {
  static String getLevel(int points) {
    if (points >= 3000) return 'Diamante';
    if (points >= 1500) return 'Oro';
    if (points >= 500) return 'Plata';
    return 'Bronce';
  }

  static Color getLevelColor(int points) {
    if (points >= 3000) return const Color(0xFF00E5FF);
    if (points >= 1500) return AppColors.gold;
    if (points >= 500) return const Color(0xFFC0C0C0);
    return const Color(0xFFCD7F32);
  }

  static int getNextLevelPoints(int points) {
    if (points >= 3000) return 3000;
    if (points >= 1500) return 3000;
    if (points >= 500) return 1500;
    return 500;
  }

  static String getLevelEmoji(int points) {
    if (points >= 3000) return '💎';
    if (points >= 1500) return '🥇';
    if (points >= 500) return '🥈';
    return '🥉';
  }
}
