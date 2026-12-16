import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/auth_progress.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import '../widgets/glass.dart';
import 'main_shell.dart';
import 'verify_email_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  bool _success = false;
  final _shake = GlobalKey<ShakeState>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final state = context.read<AppState>();
    setState(() => _busy = true);
    final String? err;
    if (state.cloudEnabled) {
      err = await state.cloudSignUp(_name.text, _email.text, _pass.text);
    } else {
      err = state.signUp(_name.text, _email.text, _pass.text);
    }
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
    final eye = IconButton(
      icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: context.muted),
      onPressed: () => setState(() => _hide = !_hide),
    );
    return GlassScaffold(
      body: Stack(children: [
        SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(height: 20),
                const Floating(child: BrandMark(size: 60)),
                const SizedBox(height: 20),
                Text('Create account', style: ts(30, w: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Start valuing properties in minutes', style: ts(14, color: context.muted)),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Full name',
                  hint: 'Ahmed Khan',
                  controller: _name,
                  validator: (v) => Validators.required(v, 'Name'),
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 16),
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
                  suffix: eye,
                  action: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Confirm password',
                  hint: '••••••••',
                  controller: _confirm,
                  obscure: _hide,
                  validator: (v) => v != _pass.text ? 'Passwords do not match' : null,
                  action: TextInputAction.done,
                ),
                const SizedBox(height: 24),
                Shake(key: _shake, child: PrimaryButton(label: 'Create Account', onPressed: _busy ? null : _submit)),
                const SizedBox(height: 24),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Text.rich(TextSpan(
                      text: 'Already have an account?  ',
                      style: ts(14, w: FontWeight.w500, color: context.muted),
                      children: [TextSpan(text: 'Log in', style: ts(14, w: FontWeight.w700, color: AppColors.primary))],
                    )),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
        if (_busy)
          Positioned.fill(
            child: AuthProgress(
              messages: const ['Creating your account…', 'Setting up your profile…', 'Almost there…'],
              success: _success,
              successText: 'Account created!',
            ),
          ),
      ]),
    );
  }
}
