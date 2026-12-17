import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';

class ProfileTokens {
  final bool dark;
  final Color brand;
  final Color page;
  final Color card;
  final Color cardBorder;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color chevron;
  final Color divider;
  final Color switchOff;
  final Color fieldFill;
  final Color fieldBorder;
  final Color dialogSurface;
  final Color dialogBorder;

  const ProfileTokens._({
    required this.dark, required this.brand, required this.page, required this.card, required this.cardBorder,
    required this.text, required this.textSecondary, required this.textMuted, required this.chevron,
    required this.divider, required this.switchOff, required this.fieldFill, required this.fieldBorder,
    required this.dialogSurface, required this.dialogBorder,
  });

  static ProfileTokens of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color brand = theme.primaryColor;

    if (theme.brightness == Brightness.dark) {
      return ProfileTokens._(
        dark: true, brand: brand, page: theme.scaffoldBackgroundColor, card: theme.cardColor,
        cardBorder: Colors.white.withValues(alpha: 0.12), text: Colors.white,
        textSecondary: Colors.white.withValues(alpha: 0.78), textMuted: Colors.white.withValues(alpha: 0.6),
        chevron: Colors.white.withValues(alpha: 0.5), divider: Colors.white.withValues(alpha: 0.1),
        switchOff: const Color(0xFF57514F), fieldFill: Colors.white.withValues(alpha: 0.05), fieldBorder: Colors.white.withValues(alpha: 0.22),
        dialogSurface: const Color(0xFF26262A), dialogBorder: Colors.white.withValues(alpha: 0.2),
      );
    }

    return ProfileTokens._(
      dark: false, brand: brand, page: const Color(0xFFF6F4F4), card: Colors.white,
      cardBorder: const Color(0xFFE4DFE0), text: const Color(0xFF1A1416),
      textSecondary: const Color(0xFF4A4246), textMuted: const Color(0xFF6B6366),
      chevron: const Color(0xFF7D7578), divider: const Color(0xFFEAE5E6), switchOff: const Color(0xFFD0CACB),
      fieldFill: const Color(0xFFFAF8F8), fieldBorder: const Color(0xFFD8D1D3),
      dialogSurface: Colors.white, dialogBorder: const Color(0xFFE4DFE0),
    );
  }

  BoxDecoration cardDecoration({Color? borderColor, double borderWidth = 1}) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
    border: Border.all(color: borderColor ?? cardBorder, width: borderWidth),
  );

  // The bright brand colour glares in the dark theme, so the banner goes deeper there.
  Color get headerColor => dark ? Color.lerp(brand, Colors.black, 0.45)! : brand;
}

// SUMMARY
// Colours of the profile screens for the light and dark themes: page, card, outline, text
// shades, dividers, the outlined card decoration, form field fill and outline, the raised dialog surface, and the brand header colour, so every profile
// widget looks the same.
