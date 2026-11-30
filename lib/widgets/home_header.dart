// The home header: launcher icon and app name on the left, the three round
// buttons on the right. Sized for elderly users; when the width runs out the
// name and the buttons keep their size and the layout changes instead. With
// very large text (or no room) they are stacked and centered.
import 'package:flutter/material.dart';

import '../utils/large_text.dart';

class HomeHeader extends StatelessWidget {
  /// The round buttons, each [buttonSize] wide.
  final List<Widget> actions;

  const HomeHeader({super.key, required this.actions});

  static const buttonSize = 56.0;
  static const iconSize = 30.0;
  static const logoSize = 44.0;
  static const _gap = 6.0;
  static const _logoGap = 8.0;
  static const _nameStyle = TextStyle(fontSize: 24, height: 1.1, fontWeight: FontWeight.bold);
  // The name is a brand: it grows with the system text only this much.
  static const _maxNameScale = 1.2;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _maxNameScale);
    final style = DefaultTextStyle.of(context).style.merge(_nameStyle);

    double widthOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, action) in actions.indexed) ...[if (index > 0) const SizedBox(width: _gap), action],
      ],
    );

    Widget brand(String name) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The launcher icon itself, so the header matches what the person
        // sees on their phone.
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.asset('assets/icon/icon.png', width: logoSize, height: logoSize),
        ),
        const SizedBox(width: _logoGap),
        Text(name, style: _nameStyle, textScaler: scaler, softWrap: false),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonsWidth = actions.length * buttonSize + (actions.length - 1) * _gap;
        // What the name may take on the same line as the buttons.
        final room = constraints.maxWidth - buttonsWidth - logoSize - 2 * _logoGap;
        final String? sideName = widthOf('Nice Radio') <= room
            ? 'Nice Radio'
            : (widthOf('Radio') <= room ? 'Nice\nRadio' : null);

        if (sideName != null && !isLargeText(context)) {
          return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [brand(sideName), buttons]);
        }
        // Very large text, or very narrow: buttons below the name, all centered.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.center,
              child: FittedBox(fit: BoxFit.scaleDown, child: brand('Nice Radio')),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.center,
              child: FittedBox(fit: BoxFit.scaleDown, child: buttons),
            ),
          ],
        );
      },
    );
  }
}
