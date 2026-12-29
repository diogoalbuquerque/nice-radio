// App version, the chosen place (changed in `PlaceScreen`), and the data usage counter
// with its reset button.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/l10n.dart';
import '../providers/platform_services_provider.dart';
import '../providers/settings_provider.dart';
import '../services/analytics_service.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import '../utils/places.dart';
import '../widgets/about_sheet.dart';
import '../widgets/section_card.dart';
import 'place_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 22, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: context.l10n.back,
                    onPressed: () {
                      ref.trackTap('settings_back');
                      Navigator.of(context).pop();
                    },
                  ),
                  Text(context.l10n.settingsTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: settingsAsync.when(
                data: (settings) => ListView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                  children: [
                    _PlaceCard(code: settings.selectedState),
                    const SizedBox(height: 16),
                    _DataUsageCard(
                      dataUsedBytes: settings.dataUsedBytes,
                      dataUsedSince: settings.dataUsedSince,
                      onReset: () {
                        ref.trackTap('data_usage_reset');
                        return notifier.resetDataUsage();
                      },
                    ),
                    const SizedBox(height: 16),
                    const _AboutCard(),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(context.l10n.settingsLoadError)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chosen place and the way to change it.
class _PlaceCard extends ConsumerWidget {
  final String? code;

  const _PlaceCard({required this.code});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = this.code;
    final country = Places.countryOf(code);
    return _SettingsCard(
      label: context.l10n.stateLabel,
      children: [
        Row(
          children: [
            if (country != null) ...[
              // The flag alone says the country, so screen readers get its name.
              Text(
                country.flag,
                semanticsLabel: country.name(context.l10n.localeName),
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                code == null ? context.l10n.noStateChosen : Places.label(code, context.l10n.localeName),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                ref.trackTap('state_picker_open');
                Navigator.of(context).push(PlaceScreen.route());
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.subtleBackground,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: Text(context.l10n.change, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _SettingsCard({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.4),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _DataUsageCard extends StatelessWidget {
  final int dataUsedBytes;
  final DateTime dataUsedSince;
  final Future<void> Function() onReset;

  const _DataUsageCard({required this.dataUsedBytes, required this.dataUsedSince, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      label: context.l10n.dataUsedLabel,
      children: [
        Text(_formatBytes(dataUsedBytes), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(context.l10n.since(DateFormat.yMMMMd(context.l10n.localeName).format(dataUsedSince)), style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onReset,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(color: AppColors.border, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          child: Text(context.l10n.resetCounter, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  /// Formats a byte count the way a person reads it, not the way a
  /// computer stores it: MB below 1 GB, GB above, one decimal place.
  static String _formatBytes(int bytes) {
    const oneMb = 1024 * 1024;
    const oneGb = oneMb * 1024;
    if (bytes < oneMb) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    if (bytes < oneGb) return '${(bytes / oneMb).toStringAsFixed(0)} MB';
    return '${(bytes / oneGb).toStringAsFixed(2)} GB';
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      label: context.l10n.aboutLabel,
      children: [
        // The whole row is the tap target (big, easy to hit) and opens the
        // About sheet; the chevron signals that it is tappable.
        Semantics(
          button: true,
          label: context.l10n.aboutSemantics,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              // A bottom sheet is not a PageRoute, so the navigator
              // observer never reports it — log it by hand.
              ProviderScope.containerOf(context).read(analyticsServiceProvider).logButtonTap('about_open');
              showAboutSheet(context);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(context.l10n.appVersion, style: const TextStyle(fontSize: 16))),
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      final version = snapshot.data?.version ?? '1.0.0';
                      return Text(version, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textSecondary));
                    },
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ),
        // Opens the store page: the stores forbid wiring the in-app review
        // dialog to a button (it may silently show nothing).
        if (ReviewService.canOpenStore) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                final container = ProviderScope.containerOf(context);
                container.read(analyticsServiceProvider).logButtonTap('rate_app');
                container.read(reviewServiceProvider).openStoreListing();
              },
              icon: const Icon(Icons.star_outline),
              label: Text(context.l10n.rateApp, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: BorderSide(color: AppColors.border, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
