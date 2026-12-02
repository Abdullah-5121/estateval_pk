import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

/// A button shown under the placeholder (used in Week 5 to reach History and Saved).
class ComingSoonAction {
  const ComingSoonAction(this.label, this.builder);
  final String label;
  final WidgetBuilder builder;
}

/// Temporary tab body for screens that are built in later weeks.
/// Delete this file in Week 6, when the last placeholder tab is replaced.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.week,
    this.showLogout = false,
    this.actions = const [],
  });

  final String title;
  final IconData icon;
  final int week;
  final bool showLogout;
  final List<ComingSoonAction> actions;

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
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  for (final a in actions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PrimaryButton(
                        label: a.label,
                        outlined: true,
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: a.builder)),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
