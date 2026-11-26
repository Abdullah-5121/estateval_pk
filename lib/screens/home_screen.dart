import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/constants.dart';
import '../data/sample_listings.dart';
import '../models/property.dart';
import '../widgets/common.dart';
import '../widgets/property_widgets.dart';
import 'property_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  String _city = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Listing> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return kListings
        .where((l) =>
            (_city == 'All' || l.city == _city) &&
            (q.isEmpty || '${l.title} ${l.area} ${l.city} ${l.type}'.toLowerCase().contains(q)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final chips = ['All', ...kCities];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Assalam o Alaikum 👋', style: ts(13, w: FontWeight.w500, color: context.muted)),
                    const SizedBox(height: 2),
                    Text('Find your dream home', style: ts(22, w: FontWeight.w700)),
                  ],
                ),
              ),
              CircleIconButton(
                icon: Icons.notifications_none_rounded,
                size: 44,
                onTap: () => toast(context, 'No new notifications'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            style: ts(14),
            decoration: InputDecoration(
              hintText: 'Search area, city or society',
              hintStyle: ts(14, color: context.muted),
              prefixIcon: Icon(Icons.search_rounded, color: context.muted),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close_rounded, color: context.muted),
                      onPressed: () => setState(_search.clear),
                    ),
              filled: true,
              fillColor: context.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.line)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: context.line)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 1.6)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => PillChip(
                label: chips[i],
                selected: _city == chips[i],
                onTap: () => setState(() => _city = chips[i]),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Featured listings',
            actionLabel: 'See all',
            onAction: () => setState(() {
              _city = 'All';
              _search.clear();
            }),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No listings found',
                message: 'Try a different city or search term.',
              ),
            )
          else
            for (final l in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: PropertyCard(
                  listing: l,
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => PropertyDetailScreen(listing: l))),
                ),
              ),
        ],
      ),
    );
  }
}
