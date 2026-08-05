import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get light => _createTheme(Brightness.light);
  static ThemeData get dark => _createTheme(Brightness.dark);

  static ThemeData _createTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? CustomColors.dark : CustomColors.light;
    
    final baseTheme = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: colors.bgPrimary,
      dividerColor: colors.divider,
      extensions: [colors],
      textTheme: GoogleFonts.dmSansTextTheme(
        TextTheme(
          displayLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 0.02 * 22, color: colors.textPrimary),
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.01 * 18, color: colors.textPrimary),
          titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.textPrimary),
          bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.5, color: colors.textPrimary),
          bodySmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: colors.textSecondary),
          labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: colors.textTimestamp),
          labelLarge: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.08 * 11, color: colors.textSecondary),
        ),
      ),
    );

    return baseTheme.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accentPrimary,
        brightness: brightness,
        primary: colors.accentPrimary,
        secondary: colors.accentBlue,
        error: colors.accentDanger,
        surface: colors.bgCard,
        onSurface: colors.textPrimary,
      ),
    );
  }
}

class CustomColors extends ThemeExtension<CustomColors> {
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgCard;
  final Color bgInput;
  final Color bubbleSent;
  final Color bubbleReceived;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTimestamp;
  final Color accentPrimary;
  final Color accentBlue;
  final Color accentDanger;
  final Color divider;
  final Color onlineDot;
  final Color unreadBadge;
  final Color readReceipt;

  CustomColors({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgCard,
    required this.bgInput,
    required this.bubbleSent,
    required this.bubbleReceived,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTimestamp,
    required this.accentPrimary,
    required this.accentBlue,
    required this.accentDanger,
    required this.divider,
    required this.onlineDot,
    required this.unreadBadge,
    required this.readReceipt,
  });

  static final light = CustomColors(
    bgPrimary: const Color(0xFFFFFFFF),
    bgSecondary: const Color(0xFFF7F7F8),
    bgCard: const Color(0xFFFFFFFF),
    bgInput: const Color(0xFFF0F0F2),
    bubbleSent: const Color(0xFFFFE2F0),
    bubbleReceived: const Color(0xFFFFFBFC),
    textPrimary: const Color(0xFF3A2D46),
    textSecondary: const Color(0xFF676071),
    textTimestamp: const Color(0xFF7A6F89),
    accentPrimary: const Color(0xFFFF99B2),
    accentBlue: const Color(0xFFB98BEB),
    accentDanger: const Color(0xFFFF5A6F),
    divider: const Color(0xFFF0E8F4),
    onlineDot: const Color(0xFFB2F2D5),
    unreadBadge: const Color(0xFFFF9AC2),
    readReceipt: const Color(0xFFF4B6FF),
  );

  static final dark = CustomColors(
    bgPrimary: const Color(0xFF0D0D0F),
    bgSecondary: const Color(0xFF141418),
    bgCard: const Color(0xFF1A1A1F),
    bgInput: const Color(0xFF1E1E26),
    bubbleSent: const Color(0xFFFFA3C1),
    bubbleReceived: const Color(0xFF2C223C),
    textPrimary: const Color(0xFFF5E9FF),
    textSecondary: const Color(0xFFB8A8C9),
    textTimestamp: const Color(0xFF9988B1),
    accentPrimary: const Color(0xFFFFC7D9),
    accentBlue: const Color(0xFFCAA8FF),
    accentDanger: const Color(0xFFFF6B8B),
    divider: const Color(0xFF3C3550),
    onlineDot: const Color(0xFF7FF2C2),
    unreadBadge: const Color(0xFFFFA0C8),
    readReceipt: const Color(0xFFB9C3FF),
  );

  @override
  CustomColors copyWith({
    Color? bgPrimary,
    Color? bgSecondary,
    Color? bgCard,
    Color? bgInput,
    Color? bubbleSent,
    Color? bubbleReceived,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTimestamp,
    Color? accentPrimary,
    Color? accentBlue,
    Color? accentDanger,
    Color? divider,
    Color? onlineDot,
    Color? unreadBadge,
    Color? readReceipt,
  }) {
    return CustomColors(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      bgCard: bgCard ?? this.bgCard,
      bgInput: bgInput ?? this.bgInput,
      bubbleSent: bubbleSent ?? this.bubbleSent,
      bubbleReceived: bubbleReceived ?? this.bubbleReceived,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTimestamp: textTimestamp ?? this.textTimestamp,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentBlue: accentBlue ?? this.accentBlue,
      accentDanger: accentDanger ?? this.accentDanger,
      divider: divider ?? this.divider,
      onlineDot: onlineDot ?? this.onlineDot,
      unreadBadge: unreadBadge ?? this.unreadBadge,
      readReceipt: readReceipt ?? this.readReceipt,
    );
  }

  @override
  CustomColors lerp(ThemeExtension<CustomColors>? other, double t) {
    if (other is! CustomColors) return this;
    return CustomColors(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t)!,
      bgCard: Color.lerp(bgCard, other.bgCard, t)!,
      bgInput: Color.lerp(bgInput, other.bgInput, t)!,
      bubbleSent: Color.lerp(bubbleSent, other.bubbleSent, t)!,
      bubbleReceived: Color.lerp(bubbleReceived, other.bubbleReceived, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTimestamp: Color.lerp(textTimestamp, other.textTimestamp, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      accentDanger: Color.lerp(accentDanger, other.accentDanger, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      onlineDot: Color.lerp(onlineDot, other.onlineDot, t)!,
      unreadBadge: Color.lerp(unreadBadge, other.unreadBadge, t)!,
      readReceipt: Color.lerp(readReceipt, other.readReceipt, t)!,
    );
  }
}
