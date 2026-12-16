import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import 'fx.dart';
import 'glass.dart';

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class Validators {
  static String? required(String? v, [String label = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    return v.length < 6 ? 'Use at least 6 characters' : null;
  }
}

// ------------------------------------------------------------------ cards
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.color,
    this.gradient,
    this.onTap,
    this.shadow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final deco = gradient != null
        ? BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: shadow
                ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.32), blurRadius: 26, offset: const Offset(0, 10))]
                : null,
          )
        : glassDecoration(context, radius: radius, shadow: shadow, fill: color);
    final content = Container(decoration: deco, padding: padding, child: child);
    return onTap == null ? content : Pressable(onTap: onTap, scale: 0.98, child: content);
  }
}

// ---------------------------------------------------------------- buttons
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.color,
    this.icon,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final Color? color;
  final IconData? icon;
  final Widget? leading; // custom icon (e.g. the Google G); wins over [icon]

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    final disabled = onPressed == null;
    final fg = outlined ? c : Colors.white;
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)]
        else if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
        Flexible(child: Text(label, style: ts(16, w: FontWeight.w600, color: fg), overflow: TextOverflow.ellipsis)),
      ],
    );
    final radius = BorderRadius.circular(16);
    final decoration = outlined
        ? BoxDecoration(
            color: context.surface,
            borderRadius: radius,
            border: Border.all(color: c.withValues(alpha: 0.7), width: 1.4),
          )
        : BoxDecoration(
            gradient: color == null
                ? AppColors.brand
                : LinearGradient(colors: [c, Color.lerp(c, Colors.black, 0.18)!]),
            borderRadius: radius,
            boxShadow: [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))],
          );
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Pressable(
        onTap: onPressed,
        scale: 0.96,
        child: Container(height: 54, width: double.infinity, decoration: decoration, alignment: Alignment.center, child: content),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 42,
    this.background,
    this.foreground,
    this.bordered = true,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color? background, foreground;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background ?? context.surface,
          border: bordered ? Border.all(color: context.glassBorder) : null,
        ),
        child: Icon(icon, size: size * 0.48, color: foreground ?? context.textColor),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.trailing, this.showBack = true});
  final String title;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBack) ...[
          CircleIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 12),
        ],
        Expanded(child: Text(title, style: ts(20, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.3),
                gradient: AppColors.brand,
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: size * 0.4, offset: Offset(0, size * 0.14))],
              ),
              child: Icon(Icons.home_rounded, color: Colors.white, size: size * 0.56),
            ),
            Positioned(
              right: -size * 0.1,
              top: -size * 0.1,
              child: Container(
                width: size * 0.36,
                height: size * 0.36,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.accent),
                child: Icon(Icons.trending_up_rounded, color: AppColors.primaryDark, size: size * 0.22),
              ),
            ),
          ],
        ),
      );
}

// ----------------------------------------------------------------- inputs
OutlineInputBorder _border(Color c, [double w = 1]) =>
    OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.obscure = false,
    this.keyboard,
    this.validator,
    this.suffix,
    this.onChanged,
    this.formatters,
    this.action,
  });

  final String? label, hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? formatters;
  final TextInputAction? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: ts(12, w: FontWeight.w500, color: context.muted)),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          validator: validator,
          onChanged: onChanged,
          inputFormatters: formatters,
          textInputAction: action,
          style: ts(15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: ts(15, color: context.muted),
            suffixIcon: suffix,
            filled: true,
            fillColor: context.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: _border(context.line),
            enabledBorder: _border(context.line),
            focusedBorder: _border(AppColors.primary, 1.6),
            errorBorder: _border(AppColors.danger),
            focusedErrorBorder: _border(AppColors.danger, 1.6),
          ),
        ),
      ],
    );
  }
}

Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) display,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.65),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: ctx.line, borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Align(alignment: Alignment.centerLeft, child: Text(title, style: ts(18, w: FontWeight.w700))),
            ),
            Flexible(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                shrinkWrap: true,
                children: [
                  for (final e in items)
                    ListTile(
                      title: Text(display(e), style: ts(15, w: FontWeight.w500)),
                      trailing: e == selected ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                      onTap: () => Navigator.pop(ctx, e),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

class PickerField<T> extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.display,
    required this.onChanged,
    this.hint = 'Select',
  });

  final String label, hint;
  final T? value;
  final List<T> items;
  final String Function(T) display;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ts(12, w: FontWeight.w500, color: context.muted)),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            final r = await showPickerSheet<T>(context, title: label, items: items, display: display, selected: value);
            if (r != null) onChanged(r);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null ? hint : display(value as T),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(15, color: value == null ? context.muted : null),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down_rounded, color: context.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StepperField extends StatelessWidget {
  const StepperField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 10,
    this.enabled = true,
  });

  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, bool active, VoidCallback f) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled && active ? f : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, size: 20, color: enabled && active ? AppColors.primary : context.muted),
          ),
        );
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ts(12, w: FontWeight.w500, color: context.muted)),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.line),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                btn(Icons.remove_rounded, value > min, () => onChanged(value - 1)),
                Text('$value', style: ts(16, w: FontWeight.w600)),
                btn(Icons.add_rounded, value < max, () => onChanged(value + 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.brand : null,
          color: selected ? null : context.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : context.glassBorder),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.30), blurRadius: 12, offset: const Offset(0, 4))]
              : null,
        ),
        child: Text(label, style: ts(13, w: FontWeight.w600, color: selected ? Colors.white : context.textColor)),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: ts(17, w: FontWeight.w700)),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionLabel!, style: ts(13, w: FontWeight.w600, color: AppColors.primary)),
          ),
      ],
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
        child: Text(label, style: ts(11, w: FontWeight.w600, color: AppColors.primaryDark)),
      );
}

class SpecChip extends StatelessWidget {
  const SpecChip(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: context.muted),
          const SizedBox(width: 4),
          Text(text, style: ts(12, w: FontWeight.w500, color: context.muted)),
        ],
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Floating(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(shape: BoxShape.circle, color: context.softFill),
                child: Icon(icon, size: 38, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: ts(18, w: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: ts(14, color: context.muted), textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              SizedBox(width: 220, child: PrimaryButton(label: actionLabel!, onPressed: onAction)),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: ctx.solid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: ts(18, w: FontWeight.w700)),
      content: Text(message, style: ts(14, color: ctx.muted)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Cancel', style: ts(14, w: FontWeight.w600, color: ctx.muted)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel,
              style: ts(14, w: FontWeight.w600, color: danger ? AppColors.danger : AppColors.primary)),
        ),
      ],
    ),
  );
  return r ?? false;
}
