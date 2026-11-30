// The enlarged home header: big logo, name and buttons, and what gives way
// when the width runs out (never the sizes).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nice_radio/l10n/l10n.dart';
import 'package:nice_radio/widgets/home_header.dart';
import 'package:nice_radio/widgets/round_button.dart';
import 'package:nice_radio/widgets/sleep_button.dart';

Widget _header(double width, double scale) => MaterialApp(
  locale: const Locale('pt'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: app!,
  ),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        child: HomeHeader(
          actions: [
            RoundButton(
              icon: Icons.light_mode,
              tooltip: 'a',
              iconSize: HomeHeader.iconSize,
              padding: HomeHeader.buttonPadding,
              onTap: () {},
            ),
            SleepButton(minutes: 120, color: Colors.blue, onTap: () {}),
            RoundButton(
              icon: Icons.settings,
              tooltip: 'b',
              iconSize: HomeHeader.iconSize,
              padding: HomeHeader.buttonPadding,
              onTap: () {},
            ),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  // The test font is 1em per glyph: "Nice Radio" is 240px and "Radio" 120px.
  // Buttons, logo and gaps take 228px of the width.
  // 370dp leaves 130px for the name: it must shrink, never break in two.
  for (final (width, below) in [(500.0, false), (370.0, false), (252.0, true)]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('${width.toInt()}dp at ${scale}x: big buttons, whole name, no overflow', (tester) async {
        await tester.pumpWidget(_header(width, scale));
        expect(tester.takeException(), isNull);
        final buttons = find.byType(IconButton);
        expect(buttons, findsNWidgets(3));
        for (var i = 0; i < 3; i++) {
          expect(tester.getSize(buttons.at(i)).width, closeTo(HomeHeader.buttonSize, 0.5));
          expect(tester.getSize(buttons.at(i)).height, closeTo(HomeHeader.buttonSize, 0.5));
        }
        final logo = tester.getSize(find.byType(ClipRRect));
        for (var i = 0; i < 3; i++) {
          expect(tester.getSize(buttons.at(i)).width, lessThanOrEqualTo(logo.width));
          expect(tester.getSize(buttons.at(i)).height, lessThanOrEqualTo(logo.height));
        }
        final header = tester.getRect(find.byType(HomeHeader));
        expect(tester.getRect(buttons.at(2)).right, lessThanOrEqualTo(header.right + 0.5));
        // At 2x the capped name needs more room, so only check 1x layouts.
        if (scale == 1) {
          final text = find.text('Nice Radio');
          expect(text, findsOneWidget);
          final name = tester.getRect(text);
          expect(tester.getRect(buttons.first).top > name.bottom, below);
          // One line (24px text, 1.1 line height), shrunk to what fits.
          expect(name.height, lessThanOrEqualTo(26.5));
          if (!below) expect(name.right, lessThanOrEqualTo(tester.getRect(buttons.first).left));
        } else {
          // Very large text: stacked, with the name block and the buttons centered.
          final logoRect = tester.getRect(find.byType(ClipRRect));
          final name = tester.getRect(find.text('Nice Radio'));
          expect((logoRect.left + name.right) / 2, closeTo(header.center.dx, 1));
          expect(
            (tester.getRect(buttons.first).left + tester.getRect(buttons.at(2)).right) / 2,
            closeTo(header.center.dx, 1),
          );
          expect(tester.getRect(buttons.first).top, greaterThan(name.bottom));
        }
      });
    }
  }
}
