import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/property.dart';
import '../models/valuation.dart';
import '../state/app_state.dart';
import 'common.dart';

// ---------------------------------------------------------- property bits
class ListingImage extends StatelessWidget {
  const ListingImage({super.key, required this.listing, required this.height, this.variant, this.child});
  final Listing listing;
  final double height;
  final int? variant;
  final Widget? child;

  static const _palettes = [
    [Color(0xFF7CC7B2), Color(0xFF1E8C74)],
    [Color(0xFF9ED8C6), Color(0xFF0E6B58)],
    [Color(0xFFB6E0D2), Color(0xFF2A9D84)],
    [Color(0xFF8FD3BF), Color(0xFF0A5A4A)],
  ];

  @override
  Widget build(BuildContext context) {
    final p = _palettes[(variant ?? listing.imageVariant) % _palettes.length];
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: p),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -14,
            child: Icon(
              listing.type == 'Plot' ? Icons.landscape_rounded : Icons.home_work_rounded,
              size: height * 0.7,
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          if (child != null) Positioned.fill(child: child!),
        ],
      ),
    );
  }
}

class VerdictBadge extends StatelessWidget {
  const VerdictBadge({super.key, required this.listing});
  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PredictionResult>(
      future: context.read<AppState>().estimateFor(listing),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox(height: 24);
        final v = verdictFor(listing.price, snap.data!.price);
        late final String label;
        late final Color color;
        switch (v) {
          case PriceVerdict.fair:
            label = '✓ Fair price';
            color = AppColors.primary;
          case PriceVerdict.below:
            label = '↓ Below market';
            color = AppColors.primary;
          case PriceVerdict.above:
            label = '↑ Above market';
            color = AppColors.warning;
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
          child: Text(label, style: ts(11, w: FontWeight.w600, color: color)),
        );
      },
    );
  }
}

class PropertyCard extends StatelessWidget {
  const PropertyCard({super.key, required this.listing, required this.onTap});
  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    return AppCard(
      padding: EdgeInsets.zero,
      radius: 20,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListingImage(
              listing: l,
              height: 130,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Align(alignment: Alignment.topLeft, child: Tag('For Sale')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatPkr(l.price), style: ts(18, w: FontWeight.w700, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('${l.title}, ${l.area}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(14, w: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 14, color: context.muted),
                    const SizedBox(width: 2),
                    Text(l.city, style: ts(12, color: context.muted)),
                  ]),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 12,
                          children: l.type == 'Plot'
                              ? [SpecChip(Icons.square_foot_rounded, '${formatSize(l.marla)} Marla')]
                              : [
                                  SpecChip(Icons.bed_outlined, '${l.bedrooms}'),
                                  SpecChip(Icons.bathtub_outlined, '${l.bathrooms}'),
                                  SpecChip(Icons.square_foot_rounded, '${formatSize(l.marla)} Marla'),
                                ],
                        ),
                      ),
                      VerdictBadge(listing: l),
                    ],
                  ),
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: context.softFill, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.home_work_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatPkr(r.result.price), style: ts(16, w: FontWeight.w700, color: AppColors.primary)),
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
