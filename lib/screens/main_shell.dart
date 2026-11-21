import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

/// Week 2 placeholder shown after login / signup.
/// Week 3 replaces this with the real bottom-navigation shell.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AppState>().userName;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 72),
                const SizedBox(height: 16),
                Text('Welcome, $name', style: ts(22, w: FontWeight.w700), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text('The main app arrives in Week 3.', style: ts(14, color: context.muted)),
                const SizedBox(height: 24),
                SizedBox(
                  width: 220,
                  child: PrimaryButton(
                    label: 'Log out',
                    outlined: true,
                    onPressed: () {
                      context.read<AppState>().logOut();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
