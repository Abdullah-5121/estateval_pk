import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../widgets/glass.dart';
import '../models/property.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(t, style: ts(11, w: FontWeight.w600, color: context.muted)),
        );

    Widget row({
      required String title,
      String? value,
      bool? toggle,
      ValueChanged<bool>? onToggle,
      VoidCallback? onTap,
    }) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            onTap: toggle == null ? onTap : () => onToggle?.call(!toggle),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: toggle == null ? 16 : 8),
            radius: 16,
            child: Row(children: [
              Expanded(child: Text(title, style: ts(15, w: FontWeight.w500))),
              if (toggle != null)
                Switch(value: toggle, activeColor: AppColors.primary, onChanged: onToggle)
              else ...[
                if (value != null) Text(value, style: ts(14, w: FontWeight.w500, color: context.muted)),
                if (onTap != null) Icon(Icons.chevron_right_rounded, color: context.muted),
              ],
            ]),
          ),
        );

    return GlassScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const ScreenHeader(title: 'Settings'),
            const SizedBox(height: 12),
            label('APPEARANCE'),
            row(
              title: 'Dark mode',
              toggle: app.themeMode == ThemeMode.dark,
              onToggle: (v) => app.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
            ),
            row(
              title: 'Currency',
              value: 'PKR',
              onTap: () => toast(context, 'PKR is the only currency for now'),
            ),
            row(
              title: 'Area unit',
              value: app.areaUnit.label,
              onTap: () async {
                final u = await showPickerSheet<AreaUnit>(
                  context,
                  title: 'Default area unit',
                  items: AreaUnit.values,
                  display: (u) => u.label,
                  selected: app.areaUnit,
                );
                if (u != null) app.setAreaUnit(u);
              },
            ),
            label('NOTIFICATIONS'),
            row(title: 'Price alerts', toggle: app.priceAlerts, onToggle: app.setPriceAlerts),
            label('ABOUT'),
            row(title: 'App version', value: '1.0.0'),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Log out',
              outlined: true,
              color: AppColors.danger,
              icon: Icons.logout_rounded,
              onPressed: () async {
                final ok = await confirmDialog(context,
                    title: 'Log out?',
                    message: 'You can log back in anytime.',
                    confirmLabel: 'Log out',
                    danger: true);
                if (!ok || !context.mounted) return;
                context.read<AppState>().logOut();
                Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
              },
            ),
          ],
        ),
      ),
    );
  }
}
