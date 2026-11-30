import 'package:flutter/material.dart';

import 'round_button.dart';
import '../l10n/l10n.dart';

/// The header's "Dormir" button: a moon icon, with the minutes left as a
/// red pill with the number centered on it while a timer runs.
class SleepButton extends StatelessWidget {
  final int minutes;
  final Color color;
  final VoidCallback onTap;

  const SleepButton({super.key, required this.minutes, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return RoundButton(
      iconWidget: SizedBox.square(
        dimension: 28,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(Icons.snooze, size: 28, color: color),
            // Red pill centered on the icon: the red is what gives the number
            // contrast. Fixed max size + `scaleDown` keep it inside the button
            // at any system font size.
            if (minutes > 0)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 26, maxWidth: 40, minHeight: 26, maxHeight: 26),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.error, borderRadius: BorderRadius.circular(13)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$minutes',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, height: 1.4, color: Theme.of(context).colorScheme.onError),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      tooltip: minutes > 0 ? context.l10n.sleepRemainingTooltip(minutes) : context.l10n.sleepTitle,
      iconSize: 28,
      padding: const EdgeInsets.all(11),
      onTap: onTap,
    );
  }
}
