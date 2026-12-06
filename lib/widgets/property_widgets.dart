import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/property.dart';
import '../models/valuation.dart';
import '../state/app_state.dart';
import 'common.dart';
import 'fx.dart';
import 'property_art.dart';

// ---------------------------------------------------------- property bits
/// The picture for a listing. Drawn in code by [PropertyArt]; swap for Image.network later.
class ListingImage extends StatelessWidget {
  const ListingImage({super.key, required this.listing, required this.height, this.variant, this.child});
  final Listing listing;
  final double height;
  final int? variant;
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      PropertyArt(listing: listing, height: height, variant: variant ?? listing.imageVariant, child: child);
}

/// What flies between a card and the detail page: just the picture, with its corners
/// easing between the card's rounded top and the full-bleed detail image. Text is never
/// part of the flight, so it can't be dragged over the page or show an underline.
Widget listingHeroShuttle(Listing l, Animation<double> anim) => AnimatedBuilder(
      animation: anim,
      builder: (_, __) => LayoutBuilder(
        builder: (_, box) => ClipRRect(
          borderRadius: BorderRadius.circular(22 * (1 - anim.value.clamp(0.0, 1.0))),
          child: ListingImage(listing: l, height: box.maxHeight.isFinite ? box.maxHeight : 160),
        ),
      ),
    );

/// Fair / below / above market chip. Uses the instant local estimate, so a list of
/// 50 cards never waits on the network.
class VerdictBadge extends StatelessWidget {
  const VerdictBadge({super.key, required this.listing, this.onImage = false});
  final Listing listing;
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final est = context.read<AppState>().localEstimate(listing);
    final v = verdictFor(listing.price, est.price);
    late final String label;
    late final Color color;
    switch (v) {
      case PriceVerdict.fair:
        label = 'Fair price';
        color = AppColors.primaryBright;
      case PriceVerdict.below:
        label = 'Below market';
        color = AppColors.sky;
      case PriceVerdict.above:
        label = 'Above market';
        color = AppColors.warning;
    }
    final icon = v == PriceVerdict.fair
        ? Icons.check_circle_rounded
        : v == PriceVerdict.below
            ? Icons.south_east_rounded
            : Icons.north_east_rounded;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: onImage ? Colors.white.withValues(alpha: 0.92) : color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: ts(11, w: FontWeight.w700, color: onImage ? AppColors.primaryDark : color)),
        ]),
      ),
    );
  }
}

/// Animated heart. Rebuilds only when this listing's saved state changes.
class SaveHeart extends StatelessWidget {
  const SaveHeart({super.key, required this.listingId, this.size = 20});
  final String listingId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<AppState, bool>((s) => s.isSaved(listingId));
    return Pressable(
      haptic: true,
      onTap: () => context.read<AppState>().toggleSaved(listingId),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.28), shape: BoxShape.circle),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: c),
          child: Icon(
            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(saved),
            size: size,
            color: saved ? const Color(0xFFFF5C7A) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class PropertyCard extends StatelessWidget {
  const PropertyCard({super.key, required this.listing, required this.onTap, this.heroTag});
  final Listing listing;
  final String? heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    return AppCard(
      padding: EdgeInsets.zero,
      radius: 22,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag ?? 'listing-${l.id}',
              flightShuttleBuilder: (_, anim, __, ___, ____) => listingHeroShuttle(l, anim),
              child: SizedBox(
                height: 160,
                child: Stack(children: [
                  Positioned.fill(child: ListingImage(listing: l, height: 160)),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                            stops: const [0.5, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(left: 12, top: 12, child: Tag('For Sale')),
                  Positioned(right: 10, top: 10, child: SaveHeart(listingId: l.id)),
                  Positioned(
                    left: 14,
                    bottom: 10,
                    child: Text(formatPkr(l.price), style: ts(20, w: FontWeight.w800, color: Colors.white)),
                  ),
                  Positioned(right: 12, bottom: 10, child: VerdictBadge(listing: l, onImage: true)),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l.title}, ${l.area}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 14, color: context.muted),
                    const SizedBox(width: 2),
                    Text(l.city, style: ts(12, color: context.muted)),
                    const Spacer(),
                    ...(l.type == 'Plot'
                        ? [SpecChip(Icons.square_foot_rounded, '${formatSize(l.marla)} Marla')]
                        : [
                            SpecChip(Icons.bed_outlined, '${l.bedrooms}'),
                            const SizedBox(width: 10),
                            SpecChip(Icons.bathtub_outlined, '${l.bathrooms}'),
                            const SizedBox(width: 10),
                            SpecChip(Icons.square_foot_rounded, '${formatSize(l.marla)}M'),
                          ]),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ValuationTile extends StatelessWidget {
  const ValuationTile({super.key, required this.record, required this.onTap});
  final ValuationRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = record;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(gradient: AppColors.brand, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.home_work_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatPkr(r.result.price), style: ts(16, w: FontWeight.w800, color: AppColors.primary)),
                const SizedBox(height: 2),
                Text('${r.input.area}, ${r.input.city}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(13, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(r.input.summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, color: context.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatDate(r.createdAt), style: ts(11, color: context.muted)),
              const SizedBox(height: 6),
              Icon(r.saved ? Icons.bookmark_rounded : Icons.chevron_right_rounded,
                  color: r.saved ? AppColors.accent : context.muted),
            ],
          ),
        ],
      ),
    );
  }
}
