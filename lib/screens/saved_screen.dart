import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/fx.dart';
import '../widgets/glass.dart';
import '../data/sample_listings.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/property_widgets.dart';
import 'property_detail_screen.dart';
import 'result_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});
  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final listings = kListings.where((l) => app.isSaved(l.id)).toList();
    final vals = app.history.where((r) => r.saved).toList();

    Widget body;
    if (_tab == 0) {
      body = listings.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No saved properties',
              message: 'Tap the heart on a listing to save it here.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                for (final l in listings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: PropertyCard(
                      listing: l,
                      heroTag: 'saved-${l.id}',
                      onTap: () => Navigator.of(context).push(slideUpRoute(PropertyDetailScreen(listing: l, heroTag: 'saved-${l.id}'))),
                    ),
                  ),
              ],
            );
    } else {
      body = vals.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved valuations',
              message: 'Tap Save on a valuation result to keep it here.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                for (final r in vals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ValuationTile(
                      record: r,
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => ResultScreen(record: r))),
                    ),
                  ),
              ],
            );
    }

    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 14),
              child: ScreenHeader(title: 'Saved'),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 12),
              child: Row(children: [
                PillChip(label: 'Listings (${listings.length})', selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
                const SizedBox(width: 8),
                PillChip(label: 'Valuations (${vals.length})', selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
              ]),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
