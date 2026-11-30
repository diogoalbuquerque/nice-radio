import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/radio_station.dart';
import '../theme/app_theme.dart';
import '../utils/large_text.dart';
import 'copy_icon_button.dart';
import 'round_button.dart';
import 'scrolling_text.dart';
import 'section_card.dart';
import 'station_avatar.dart';

/// The main "what's playing" card on the home screen: the station's
/// avatar/genre/name, and — when the stream sends one — the current song
/// title with a copy button.
class StationCard extends StatelessWidget {
  final RadioStation station;
  final String? nowPlaying;
  final bool justCopied;
  final VoidCallback onCopy;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const StationCard({
    super.key,
    required this.station,
    required this.nowPlaying,
    required this.justCopied,
    required this.onCopy,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  Widget _genreChip(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(color: AppColors.chipBackground, borderRadius: BorderRadius.circular(999)),
        child: Text(
          station.genreLabel(context.l10n.genericGenre),
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
      );

  /// The star button: a 30px icon with 4px around it.
  static const _favoriteSize = 38.0;

  // The favorite toggle lives on the card of the station it affects. Circled
  // like the volume buttons so it reads as a button; orange when set.
  Widget _favoriteButton(BuildContext context) => RoundButton(
        icon: isFavorite ? Icons.star : Icons.star_border,
        color: isFavorite ? AppColors.favorite : AppColors.textSecondary,
        tooltip: isFavorite ? context.l10n.removeFavorite : context.l10n.addFavorite,
        iconSize: 30,
        padding: const EdgeInsets.all(4),
        constraints: const BoxConstraints(),
        onTap: onToggleFavorite,
      );

  Widget _name() => ScrollingText(text: station.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));

  @override
  Widget build(BuildContext context) {
    final large = isLargeText(context);
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (large) ...[
            // The empty box balances the star, so the logo sits in the middle.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: _favoriteSize),
                Expanded(child: Center(child: StationAvatar(station: station, size: 72))),
                _favoriteButton(context),
              ],
            ),
            const SizedBox(height: 8),
            Center(child: _genreChip(context)),
            const SizedBox(height: 5),
            Center(child: _name()),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                StationAvatar(station: station, size: 72),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The star sits on the genre row, not beside the whole
                      // column, so the station name runs to the card's right
                      // edge like the song title below it.
                      Row(
                        children: [
                          Expanded(child: Align(alignment: Alignment.centerLeft, child: _genreChip(context))),
                          _favoriteButton(context),
                        ],
                      ),
                      const SizedBox(height: 5),
                      _name(),
                    ],
                  ),
                ),
              ],
            ),
          // "Tocando agora" only appears when the stream actually sent a
          // song title — see PlayerNotifier's ICY metadata listener. Many
          // stations never send one, and hiding the block entirely (over
          // showing an empty/placeholder one) was an explicit request.
          if (nowPlaying != null && nowPlaying!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: large ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(Icons.music_note, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                // Normal text: the label takes the free space, so the copy button
                // sits at the edge. Large text: both stay together, centered.
                Flexible(
                  fit: large ? FlexFit.loose : FlexFit.tight,
                  child: Text(
                    context.l10n.nowPlaying,
                    textAlign: large ? TextAlign.center : TextAlign.start,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.4),
                  ),
                ),
                if (large) const SizedBox(width: 8),
                CopyIconButton(justCopied: justCopied, onTap: onCopy),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: large ? Alignment.center : Alignment.centerLeft,
              child: ScrollingText(
                text: nowPlaying!,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
