// The "Sobre" bottom sheet: icon, name, version, what the app does and why
// it exists. Opened from the version row in Settings.
//
// Lives in `widgets/` (not `screens/`) because it is a self-contained piece
// that needs nothing from the rest of the app.
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Slides up from the bottom and can be dragged to full height, because at
/// large accessibility text sizes the content does not fit in half a screen.
Future<void> showAboutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, controller) => _AboutContent(controller: controller),
    ),
  );
}

class _AboutContent extends StatelessWidget {
  final ScrollController controller;

  const _AboutContent({required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final features = [
      (Icons.my_location, l10n.featureState),
      (Icons.play_circle_fill, l10n.featureEasy),
      (Icons.star, l10n.featureFavorites),
      (Icons.snooze, l10n.featureSleep),
      (Icons.lightbulb, l10n.featureNight),
      (Icons.mic, l10n.featureVoice),
    ];
    return ListView(
      controller: controller,
      // `useSafeArea` only covers the top; without the bottom inset the last
      // paragraph slides under the Android navigation bar (edge-to-edge).
      padding: EdgeInsets.fromLTRB(24, 12, 24, 32 + MediaQuery.viewPaddingOf(context).bottom),
      children: [
        Center(
          child: Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3)),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              'assets/icon/icon.png',
              width: 96,
              height: 96,
              semanticLabel: l10n.aboutIconLabel,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Center(child: Text('Nice Radio', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
        const SizedBox(height: 2),
        Center(
          child: FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) => Text(
              l10n.version(snapshot.data?.version ?? '').trim(),
              style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _Heading(l10n.aboutWhatTitle),
        Text(
          l10n.aboutWhat,
          style: const TextStyle(fontSize: 17, height: 1.4),
        ),
        const SizedBox(height: 22),
        _Heading(l10n.aboutFeaturesTitle),
        for (final (icon, text) in features)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(text, style: const TextStyle(fontSize: 16, height: 1.35))),
              ],
            ),
          ),
        const SizedBox(height: 12),
        _Heading(l10n.aboutWhyTitle),
        Text(
          l10n.aboutWhy,
          style: const TextStyle(fontSize: 17, height: 1.4),
        ),
        const SizedBox(height: 22),
        _Heading(l10n.aboutSafeTitle),
        Text(
          l10n.aboutSafe,
          style: const TextStyle(fontSize: 17, height: 1.4),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        header: true,
        child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
