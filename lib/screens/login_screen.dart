import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'main_shell.dart';
import 'signup_screen.dart';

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

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final err = context.read<AppState>().logIn(_email.text, _pass.text);
    if (err != null) {
      toast(context, err);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainShell()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BrandMark(),
                const SizedBox(height: 20),
                Text('Welcome back', style: ts(28, w: FontWeight.w700)),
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
                    onPressed: () => toast(context, 'Password reset needs a backend - coming soon'),
                    child: Text('Forgot password?', style: ts(13, w: FontWeight.w600, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 4),
                PrimaryButton(label: 'Log In', onPressed: _submit),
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
                  icon: Icons.login_rounded,
                  onPressed: () => toast(context, 'Google sign-in will arrive with Firebase Auth'),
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
    );
  }
}
