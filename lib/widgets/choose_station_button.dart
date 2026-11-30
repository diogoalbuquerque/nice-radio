import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import 'tuner_icon.dart';

/// The "Escolher estação" button at the bottom of the home screen, opening
/// the full station list.
class ChooseStationButton extends StatelessWidget {
  final VoidCallback onTap;

  const ChooseStationButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TunerIcon(),
              const SizedBox(width: 12),
              // Flexible: the label is longer in other languages and at 2x text.
              Flexible(child: Text(context.l10n.chooseStation, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
    );
  }
}
