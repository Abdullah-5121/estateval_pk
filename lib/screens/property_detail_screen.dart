import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/glass.dart';
import '../models/property.dart';
import '../models/valuation.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import '../widgets/property_widgets.dart';

class PropertyDetailScreen extends StatefulWidget {
  const PropertyDetailScreen({super.key, required this.listing, this.heroTag});
  final Listing listing;
  final String? heroTag;
  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  final _ctrl = PageController();
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _contact(Listing l) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Contact seller', style: ts(18, w: FontWeight.w700)),
              const SizedBox(height: 16),
              Row(children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primary),
                  child: const Icon(Icons.person_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.seller, style: ts(15, w: FontWeight.w600)),
                    Text(l.phone, style: ts(13, color: ctx.muted)),
                  ]),
                ),
              ]),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Copy number',
                icon: Icons.copy_rounded,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: l.phone));
                  Navigator.pop(ctx);
                  toast(context, 'Number copied');
                },
              ),
              const SizedBox(height: 8),
              Text('Calling / WhatsApp can be added later with url_launcher.',
                  style: ts(12, color: ctx.muted)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    final app = context.watch<AppState>();
    final saved = app.isSaved(l.id);
    final specs = l.type == 'Plot'
        ? [(formatSize(l.marla), 'Marla'), (formatSize(l.marla / 20), 'Kanal'), (l.type, 'Type')]
        : [('${l.bedrooms}', 'Bedrooms'), ('${l.bathrooms}', 'Bathrooms'), (formatSize(l.marla), 'Marla')];

    return GlassScaffold(
      body: Column(
        children: [
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
            child: SizedBox(
              height: 300,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _ctrl,
                    itemCount: 3,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) {
                      final img = ListingImage(listing: l, height: 300, variant: l.imageVariant + i);
                      if (i != 0) return img;
                      return Hero(
                        tag: widget.heroTag ?? 'listing-${l.id}',
                        flightShuttleBuilder: (_, anim, __, ___, ____) => listingHeroShuttle(l, anim),
                        child: img,
                      );
                    },
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: RouteFade(child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleIconButton(
                              icon: Icons.arrow_back_rounded,
                              bordered: false,
                              background: Colors.white,
                              foreground: AppColors.textLight,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                            CircleIconButton(
                              icon: saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              bordered: false,
                              background: Colors.white,
                              foreground: saved ? AppColors.danger : AppColors.textLight,
                              onTap: () => context.read<AppState>().toggleSaved(l.id),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 0,
                    right: 0,
                    child: RouteFade(child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(i == _page ? 1 : 0.55),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    )),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RouteFade(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CountUp(
                        value: l.price,
                        builder: (_, v) => Text(formatPkrLong(v), style: ts(26, w: FontWeight.w800, color: AppColors.primary)),
                      ),
                      const Tag('For Sale'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('${l.title}, ${l.area}', style: ts(19, w: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 16, color: context.muted),
                    const SizedBox(width: 4),
                    Text(l.location, style: ts(13, color: context.muted)),
                  ]),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < specs.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: glassDecoration(context, radius: 16),
                            child: Column(children: [
                              Text(specs[i].$1, style: ts(20, w: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(specs[i].$2, style: ts(12, color: context.muted)),
                            ]),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  _MlCard(listing: l),
                ],
              ),
            )),
          ),
          RouteFade(child: Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            decoration: BoxDecoration(
              color: context.solid.withValues(alpha: context.isDark ? 0.82 : 0.9),
              border: Border(top: BorderSide(color: context.glassBorder)),
            ),
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 128,
                    child: PrimaryButton(
                      label: saved ? 'Saved' : 'Save',
                      outlined: true,
                      icon: saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      onPressed: () => context.read<AppState>().toggleSaved(l.id),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: PrimaryButton(label: 'Contact seller', onPressed: () => _contact(l))),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class _MlCard extends StatefulWidget {
  const _MlCard({required this.listing});
  final Listing listing;

  @override
  State<_MlCard> createState() => _MlCardState();
}

enum _MlStatus { loading, ready, offline }

class _MlCardState extends State<_MlCard> {
  _MlStatus _status = _MlStatus.loading;
  PredictionResult? _est;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    final cached = app.cachedModelEstimate(widget.listing);
    if (cached != null) {
      _est = cached;
      _status = _MlStatus.ready;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _status = _MlStatus.loading);
    try {
      final r = await context.read<AppState>().modelEstimateFor(widget.listing);
      if (!mounted) return;
      setState(() {
        _est = r;
        _status = _MlStatus.ready;
      });
    } catch (_) {
      // Offline, server asleep or any error: no pretend estimate, ask the user to connect.
      if (mounted) setState(() => _status = _MlStatus.offline);
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final white = Colors.white.withValues(alpha: 0.7);
    Widget body;
    switch (_status) {
      case _MlStatus.loading:
        body = Row(children: [
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
          const SizedBox(width: 10),
          Expanded(child: Text('Asking the price model… (first time can take a minute)', style: ts(13, color: AppColors.mint))),
        ]);
      case _MlStatus.offline:
        body = Row(children: [
          const Icon(Icons.wifi_off_rounded, size: 22, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Connect to the internet to see the model\'s price estimate',
                  style: ts(13, w: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 2),
              Text('Once loaded it is saved for offline use.', style: ts(11, color: white)),
            ]),
          ),
          const SizedBox(width: 8),
          Pressable(
            onTap: _load,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
              child: Text('Retry', style: ts(12, w: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ]);
      case _MlStatus.ready:
        final est = _est!;
        final diff = (listing.price - est.price) / est.price * 100;
        final note = diff.abs() < 1
            ? 'in line with the estimate'
            : 'about ${diff.abs().toStringAsFixed(0)}% ${diff < 0 ? 'below' : 'above'} estimate';
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatPkrLong(est.price), style: ts(22, w: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 4),
            Text('Listed ${formatCompact(listing.price)} · $note', style: ts(12, color: AppColors.mint)),
            if (est.isPlaceholder) ...[
              const SizedBox(height: 6),
              Text('Built-in estimate - this build has no model server address set.', style: ts(11, color: white)),
            ],
          ],
        );
    }
    return AppCard(
      gradient: AppColors.hero,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.accent),
              const SizedBox(width: 6),
              Text('ML FAIR PRICE ESTIMATE', style: ts(11, w: FontWeight.w600, color: AppColors.accent)),
            ]),
            const SizedBox(height: 8),
            AnimatedSize(duration: const Duration(milliseconds: 250), alignment: Alignment.topLeft, child: body),
          ],
        ),
      ),
    );
  }
}
