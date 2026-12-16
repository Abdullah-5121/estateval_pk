import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/auth_progress.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import '../widgets/glass.dart';
import '../widgets/google_logo.dart';
import 'main_shell.dart';
import 'signup_screen.dart';
import 'verify_email_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  bool _success = false;
  final _shake = GlobalKey<ShakeState>();
  List<String> _msgs = const ['Signing you in…'];

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final state = context.read<AppState>();
    setState(() {
      _busy = true;
      _msgs = const ['Signing you in…', 'Checking your credentials…', 'Syncing your saved homes…'];
    });
    final err = state.cloudEnabled
        ? await state.cloudLogIn(_email.text, _pass.text)
        : state.logIn(_email.text, _pass.text);
    await _done(err);
  }

  Future<void> _google() async {
    if (_busy) return;
    final state = context.read<AppState>();
    if (!state.cloudEnabled) {
      toast(context, 'Google sign-in needs Firebase - see docs/FIREBASE_SETUP.md');
      return;
    }
    setState(() {
      _busy = true;
      _msgs = const ['Opening Google…', 'Verifying your account…', 'Syncing your saved homes…'];
    });
    await _done(await state.cloudGoogleSignIn());
  }

  Future<void> _forgot() async {
    final state = context.read<AppState>();
    if (!state.cloudEnabled) {
      toast(context, 'Password reset needs Firebase - see docs/FIREBASE_SETUP.md');
      return;
    }
    if (Validators.email(_email.text) != null) {
      toast(context, 'Type your email above first');
      return;
    }
    final err = await state.sendPasswordReset(_email.text);
    if (!mounted) return;
    toast(context, err ?? 'Password reset email sent. Check your inbox.');
  }

  Future<void> _done(String? err) async {
    if (!mounted) return;
    if (err != null) {
      setState(() => _busy = false);
      _shake.currentState?.shake();
      toast(context, err);
      return;
    }
    setState(() => _success = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final next = context.read<AppState>().needsEmailVerification ? const VerifyEmailScreen(autoSend: true) : const MainShell();
    Navigator.of(context).pushAndRemoveUntil(fadeRoute(next), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: Stack(children: [
        SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Floating(child: BrandMark(size: 64)),
                const SizedBox(height: 22),
                Text('Welcome back', style: ts(30, w: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Log in to value your property', style: ts(14, color: context.muted)),
                const SizedBox(height: 28),
                AppTextField(
                  label: 'Email',
                  hint: 'you@email.com',
                  controller: _email,
                  keyboard: TextInputType.emailAddress,
                  validator: Validators.email,
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _pass,
                  obscure: _hide,
                  validator: Validators.password,
                  action: TextInputAction.done,
                  suffix: IconButton(
                    icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.muted),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgot,
                    child: Text('Forgot password?', style: ts(13, w: FontWeight.w600, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 4),
                Shake(key: _shake, child: PrimaryButton(label: 'Log In', onPressed: _busy ? null : _submit)),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: Divider(color: context.line)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or continue with', style: ts(12, w: FontWeight.w500, color: context.muted)),
                  ),
                  Expanded(child: Divider(color: context.line)),
                ]),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Continue with Google',
                  outlined: true,
                  color: context.textColor,
                  leading: const GoogleLogo(),
                  onPressed: _busy ? null : _google,
                ),
                const SizedBox(height: 28),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen())),
                    child: Text.rich(TextSpan(
                      text: 'New here?  ',
                      style: ts(14, w: FontWeight.w500, color: context.muted),
                      children: [TextSpan(text: 'Sign up', style: ts(14, w: FontWeight.w700, color: AppColors.primary))],
                    )),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
        if (_busy) Positioned.fill(child: AuthProgress(messages: _msgs, success: _success)),
      ]),
    );
  }
}
