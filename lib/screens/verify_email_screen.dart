import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import '../widgets/glass.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// Shown after an email/password sign-up (and to any unverified account that logs in).
/// The person opens the link in the email; this screen notices on its own (every few seconds
/// and whenever the app comes back to the front) and continues into the app.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, this.autoSend = false});

  /// Send the verification email as soon as the screen opens (after sign-up or log-in).
  /// The result is shown on screen, so a failed send is never silent.
  final bool autoSend;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> with WidgetsBindingObserver {
  static const _cooldown = 60;
  Timer? _poll;
  Timer? _tick;
  int _wait = 0;
  bool _checking = false;
  bool _verified = false;
  bool _sending = false;
  String? _status; // last send result, shown under the address
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.autoSend) WidgetsBinding.instance.addPostFrameCallback((_) => _resend());
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _check(silent: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check(silent: true);
  }

  void _startCooldown() {
    _tick?.cancel();
    setState(() => _wait = _cooldown);
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_wait <= 1) {
        t.cancel();
        setState(() => _wait = 0);
      } else {
        setState(() => _wait--);
      }
    });
  }

  Future<void> _check({bool silent = false}) async {
    if (_checking || _verified) return;
    final app = context.read<AppState>();
    setState(() => _checking = true);
    final ok = await app.checkEmailVerified();
    if (!mounted) return;
    setState(() => _checking = false);
    if (!ok) {
      if (!silent) toast(context, 'Not verified yet. Open the link in the email (check Spam too).');
      return;
    }
    _poll?.cancel();
    setState(() => _verified = true);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(fadeRoute(const MainShell()), (r) => false);
  }

  Future<void> _resend() async {
    if (_wait > 0 || _sending) return;
    final app = context.read<AppState>();
    setState(() => _sending = true);
    final err = await app.resendVerification();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _statusIsError = err != null;
      _status = err ?? 'Email sent. It can take a minute - also check Spam / Promotions.';
    });
    if (err == null) _startCooldown();
  }

  Future<void> _useAnother() async {
    final app = context.read<AppState>();
    final nav = Navigator.of(context);
    app.logOut();
    nav.pushAndRemoveUntil(fadeRoute(const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select<AppState, String>((s) => s.userEmail);
    return GlassScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Floating(
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      gradient: AppColors.brand,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 30, offset: const Offset(0, 12))],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: c),
                      child: Icon(
                        _verified ? Icons.check_rounded : Icons.mark_email_unread_rounded,
                        key: ValueKey(_verified),
                        size: 52,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(_verified ? 'Email verified!' : 'Verify your email', style: ts(28, w: FontWeight.w800), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text(
                  _verified ? 'Taking you in…' : 'We sent a verification link to',
                  textAlign: TextAlign.center,
                  style: ts(14, color: context.muted),
                ),
                if (!_verified) ...[
                  const SizedBox(height: 4),
                  Text(email, textAlign: TextAlign.center, style: ts(15, w: FontWeight.w700, color: AppColors.primary)),
                  if (_sending || _status != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _sending ? 'Sending the email…' : _status!,
                      textAlign: TextAlign.center,
                      style: ts(13, w: FontWeight.w600, color: _statusIsError ? AppColors.danger : AppColors.primary),
                    ),
                  ],
                  const SizedBox(height: 18),
                  AppCard(
                    child: Column(children: [
                      _step(context, Icons.mail_outline_rounded, 'Open the email from EstateVal PK'),
                      const SizedBox(height: 10),
                      _step(context, Icons.touch_app_rounded, 'Tap the verification link'),
                      const SizedBox(height: 10),
                      _step(context, Icons.arrow_back_rounded, 'Come back here - we continue automatically'),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  Text("Can't find it? Look in Spam / Promotions.", style: ts(12, color: context.muted)),
                  const SizedBox(height: 22),
                  PrimaryButton(label: _checking ? 'Checking…' : "I've verified my email", onPressed: _checking ? null : () => _check()),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: _wait > 0 ? 'Resend email in ${_wait}s' : (_sending ? 'Sending…' : 'Resend email'),
                    outlined: true,
                    color: context.textColor,
                    onPressed: (_wait > 0 || _sending) ? null : _resend,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _useAnother,
                    child: Text('Wrong email? Use a different account',
                        style: ts(13, w: FontWeight.w600, color: AppColors.primary)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _step(BuildContext context, IconData icon, String text) => Row(children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: context.softFill, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: ts(13, w: FontWeight.w500))),
      ]);
}
