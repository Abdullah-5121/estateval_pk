import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'history_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final app = context.read<AppState>();
    final ctrl = TextEditingController(text: app.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit name', style: ts(18, w: FontWeight.w700)),
        content: AppTextField(controller: ctrl, hint: 'Your name'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: ts(14, w: FontWeight.w600, color: ctx.muted))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text('Save', style: ts(14, w: FontWeight.w600, color: AppColors.primary)),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null) app.updateName(name);
  }

  void _help(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How EstateVal PK works', style: ts(18, w: FontWeight.w700)),
              const SizedBox(height: 14),
              for (final t in const [
                'Open the Valuate tab and enter city, area, type, rooms and size.',
                'Our model returns an estimated price, a range and a confidence level.',
                'Save results, review your history, and compare two properties.',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_rounded, size: 16, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t, style: ts(14, height: 1.4))),
                  ]),
                ),
              const SizedBox(height: 6),
              Text('Estimates are indicative and are not a formal valuation.', style: ts(12, color: ctx.muted)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    Widget stat(String v, String l) => Expanded(
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(children: [
              Text(v, style: ts(20, w: FontWeight.w700, color: AppColors.primary)),
              const SizedBox(height: 2),
              Text(l, style: ts(12, color: context.muted)),
            ]),
          ),
        );
    Widget item(IconData icon, String label, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Icon(icon, size: 22, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: ts(15, w: FontWeight.w500))),
              Icon(Icons.chevron_right_rounded, color: context.muted),
            ]),
          ),
        );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        children: [
          Center(
            child: GestureDetector(
              onTap: () => _editName(context),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: context.softFill),
                    child: Text(app.initials, style: ts(30, w: FontWeight.w700, color: AppColors.primary)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(app.userName, style: ts(22, w: FontWeight.w700)),
                      const SizedBox(width: 6),
                      Icon(Icons.edit_outlined, size: 16, color: context.muted),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(app.userEmail, style: ts(13, color: context.muted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            stat('${app.savedListings.length}', 'Saved'),
            const SizedBox(width: 10),
            stat('${app.history.length}', 'Valuations'),
            const SizedBox(width: 10),
            stat('${app.savedValuationCount}', 'Bookmarked'),
          ]),
          const SizedBox(height: 20),
          item(Icons.favorite_border_rounded, 'Saved Properties',
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SavedScreen()))),
          item(Icons.history_rounded, 'Valuation History',
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HistoryScreen()))),
          item(Icons.settings_outlined, 'Settings',
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
          item(Icons.help_outline_rounded, 'Help & Support', () => _help(context)),
        ],
      ),
    );
  }
}
