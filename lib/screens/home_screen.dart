import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/constants.dart';
import '../data/sample_listings.dart';
import '../models/property.dart';
import '../state/app_state.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import '../widgets/glass.dart';
import '../widgets/property_art.dart';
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
  PriceVerdict? _verdict; // null = any

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Good night';
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<Listing> _filtered(AppState state) {
    final q = _search.text.trim().toLowerCase();
    return kListings.where((l) {
      if (_city != 'All' && l.city != _city) return false;
      if (_verdict != null && verdictFor(l.price, state.localEstimate(l).price) != _verdict) return false;
      return q.isEmpty || '${l.title} ${l.area} ${l.city} ${l.type}'.toLowerCase().contains(q);
    }).toList();
  }

  void _open(Listing l) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(slideUpRoute(PropertyDetailScreen(listing: l)));
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final list = _filtered(state);
    final chips = ['All', ...kCities];
    final firstName = state.userName.trim().split(RegExp(r'\s+')).first;
    final featured = kListings
        .where((l) => (_city == 'All' || l.city == _city) && verdictFor(l.price, state.localEstimate(l).price) == PriceVerdict.below)
        .take(6)
        .toList();
    final showFeatured = (_verdict == null || _verdict == PriceVerdict.below) && _search.text.trim().isEmpty && featured.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.primary,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverToBoxAdapter(
                child: FadeSlideIn(
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${_greeting()}, $firstName', style: ts(13, w: FontWeight.w500, color: context.muted)),
                        const SizedBox(height: 2),
                        Text('Find your dream home', style: ts(24, w: FontWeight.w800)),
                      ]),
                    ),
                    CircleIconButton(
                      icon: Icons.notifications_none_rounded,
                      size: 44,
                      onTap: () => toast(context, 'No new notifications'),
                    ),
                    const SizedBox(width: 10),
                    Pressable(
                      onTap: () => state.setTab(3),
                      child: const UserAvatar(size: 44, ring: true),
                    ),
                  ]),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: FadeSlideIn(
                  delay: stagger(1),
                  child: DecoratedBox(
                    decoration: glassDecoration(context, radius: 18),
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      style: ts(14),
                      decoration: InputDecoration(
                        hintText: 'Search area, city or type',
                        hintStyle: ts(14, color: context.muted),
                        prefixIcon: Icon(Icons.search_rounded, color: context.muted),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                icon: Icon(Icons.close_rounded, color: context.muted),
                                onPressed: () => setState(_search.clear),
                              ),
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: FadeSlideIn(
                  delay: stagger(2),
                  child: SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: chips.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => PillChip(
                        label: chips[i],
                        selected: _city == chips[i],
                        onTap: () => setState(() => _city = chips[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final f in <(String, PriceVerdict?)>[
                        ('Any price', null),
                        ('Fair price', PriceVerdict.fair),
                        ('Below market', PriceVerdict.below),
                        ('Above market', PriceVerdict.above),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: PillChip(
                            label: f.$1,
                            selected: _verdict == f.$2,
                            onTap: () => setState(() => _verdict = f.$2),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (showFeatured) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                sliver: SliverToBoxAdapter(child: SectionHeader(title: 'Hot deals - below market')),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 214,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: featured.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (_, i) => _FeaturedCard(listing: featured[i], onTap: () => _open(featured[i])),
                  ),
                ),
              ),
            ],
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: '${list.length} ${list.length == 1 ? 'listing' : 'listings'}',
                  actionLabel: (_city != 'All' || _verdict != null || _search.text.isNotEmpty) ? 'Clear' : null,
                  onAction: () => setState(() {
                    _city = 'All';
                    _verdict = null;
                    _search.clear();
                  }),
                ),
              ),
            ),
            if (list.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 30, bottom: 140),
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No listings found',
                    message: 'Try a different city, filter or search term.',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, kNavSpace + 16),
                sliver: SliverList.builder(
                  itemCount: list.length,
                  addAutomaticKeepAlives: false,
                  itemBuilder: (_, i) {
                    final l = list[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: FadeSlideIn(
                        key: ValueKey(l.id),
                        delay: i < 4 ? stagger(i) : Duration.zero,
                        child: RepaintBoundary(child: PropertyCard(listing: l, onTap: () => _open(l))),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.listing, required this.onTap});
  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: 250,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: PropertyArt(
            listing: l,
            height: 214,
            variant: l.imageVariant + 1,
            child: Stack(children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                      stops: const [0.4, 1],
                    ),
                  ),
                ),
              ),
              Positioned(right: 10, top: 10, child: SaveHeart(listingId: l.id)),
              Positioned(left: 12, top: 12, child: VerdictBadge(listing: l, onImage: true)),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(formatPkr(l.price), style: ts(20, w: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text('${l.title}, ${l.area}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(13, w: FontWeight.w600, color: Colors.white)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
