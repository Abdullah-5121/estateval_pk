import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

/// Temporary tab body for screens that are built in later weeks.
/// Delete this file in Week 6, when the last placeholder tab is replaced.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.week,
    this.showLogout = false,
  });

  final String title;
  final IconData icon;
  final int week;
  final bool showLogout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: ScreenHeader(title: title, showBack: false),
          ),
          Expanded(
            child: EmptyState(
              icon: icon,
              title: 'Coming in Week $week',
              message: 'This screen is part of a later branch.',
              actionLabel: showLogout ? 'Log out' : null,
              onAction: showLogout
                  ? () {
                      context.read<AppState>().logOut();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
