import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A radio's tuning ruler with its needle, on the "Escolher estação" button:
/// wide, no frame, thin grey marks and a thick blue needle (chosen by the owner
/// from a mockup). Drawn by hand because Material has no such glyph. The needle
/// stands out by its shape too (taller, thicker), not only by color.
class TunerIcon extends StatelessWidget {
  // Not `const` on purpose: `AppColors` follows a static flag, and Flutter
  // would reuse a const instance without reading the new colors.
  // ignore: prefer_const_constructors_in_immutables
  TunerIcon({super.key});

  static const size = Size(46, 24);

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: size, painter: _TunerPainter(marks: AppColors.textSecondary, needle: AppColors.primary));
}

class _TunerPainter extends CustomPainter {
  final Color marks;
  final Color needle;

  const _TunerPainter({required this.marks, required this.needle});

  @override
  void paint(Canvas canvas, Size size) {
    final mark = Paint()
      ..color = marks
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    // (x, half height): long marks at the ends and middle, short between.
    for (final (x, half) in const [
      (2.0, 7.0), (7.25, 4.0), (12.5, 4.0), (17.75, 4.0), (23.0, 7.0), (28.25, 4.0), (38.75, 4.0), (44.0, 7.0), //
    ]) {
      canvas.drawLine(Offset(x, 12 - half), Offset(x, 12 + half), mark);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(31, 0, 5, 24), const Radius.circular(2.5)),
      Paint()..color = needle,
    );
  }

  // The colors change with "modo noturno".
  @override
  bool shouldRepaint(_TunerPainter old) => old.marks != marks || old.needle != needle;
}
