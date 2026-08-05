import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LayoutService {
  static final Map<String, double> _heightCache = {};

  static double getMessageHeight(String text, double maxWidth, bool isOwn) {
    // Cache check
    final key = '$text-$maxWidth-$isOwn';
    if (_heightCache.containsKey(key)) return _heightCache[key]!;

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth - 24); // 24 = horizontal padding 12*2

    // Retro Bubble Height Calculation:
    // Text height + vertical padding (12*2) + border (3*2) + margin bottom (16)
    // + BlockUser label height (12) for own messages
    double h = textPainter.height + 24 + 6 + 16;
    if (isOwn) h += 14;

    _heightCache[key] = h;
    return h;
  }

  static void clearCache() => _heightCache.clear();
}
