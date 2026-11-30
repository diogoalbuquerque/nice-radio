// The home header: launcher icon and app name on the left, the three round
// buttons on the right. Sized for elderly users. The name is always on one line
// (by request): when the width runs out only the name shrinks. With very large
// text (or almost no room) the two are stacked and centered.
import 'package:flutter/material.dart';

import '../utils/large_text.dart';

class HomeHeader extends StatelessWidget {
  /// The round buttons, each [buttonSize] wide.
  final List<Widget> actions;

  const HomeHeader({super.key, required this.actions});

  static const logoSize = 50.0;

  /// The buttons are never bigger than the radio icon (owner's rule).
  static const buttonSize = logoSize;
  static const iconSize = 28.0;
  static const buttonPadding = EdgeInsets.all((buttonSize - iconSize) / 2);
  static const _gap = 6.0;
  static const _logoGap = 8.0;
  static const _nameStyle = TextStyle(fontSize: 24, height: 1.1, fontWeight: FontWeight.bold);
  // The name is a brand: it grows with the system text only this much.
  static const _maxNameScale = 1.2;
  // Beside the buttons, less than this would make the name unreadable.
  static const _minSideNameWidth = 70.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _maxNameScale);

    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, action) in actions.indexed) ...[if (index > 0) const SizedBox(width: _gap), action],
      ],
    );

    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The launcher icon itself, so the header matches what the person
        // sees on their phone.
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset('assets/icon/icon.png', width: logoSize, height: logoSize),
        ),
        const SizedBox(width: _logoGap),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Nice Radio', maxLines: 1, softWrap: false, style: _nameStyle, textScaler: scaler),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonsWidth = actions.length * buttonSize + (actions.length - 1) * _gap;
        // What the name may take on the same line as the buttons.
        final room = constraints.maxWidth - buttonsWidth - logoSize - 2 * _logoGap;

        if (room >= _minSideNameWidth && !isLargeText(context)) {
          return Row(
            children: [
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: brand),
              ),
              const SizedBox(width: _logoGap),
              buttons,
            ],
          );
        }
        // Very large text, or very narrow: buttons below the name, all centered.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: brand),
            const SizedBox(height: 10),
            Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: buttons),
            ),
          ],
        );
      },
    );
  }
}
