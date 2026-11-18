import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/constants.dart';
import '../widgets/common.dart';

/// Week 1 demo: shows every shared widget so the design system can be tested
/// on a phone before any real screen exists. Removed/replaced in Week 2.
class DesignDemoScreen extends StatefulWidget {
  const DesignDemoScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<DesignDemoScreen> createState() => _DesignDemoScreenState();
}

class _DesignDemoScreenState extends State<DesignDemoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '48500000');

  String _city = kCities.first;
  String? _area;
  int _beds = 3;
  int _chip = 0;

  static const _chipLabels = ['LHR', 'ISB', 'KHI', 'RWP'];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Widget _section(String title, Widget child) => Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: title),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final price = double.tryParse(_priceCtrl.text) ?? 0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            ScreenHeader(
              title: 'Design system',
              showBack: false,
              trailing: CircleIconButton(
                icon: context.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                onTap: widget.onToggleTheme,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const BrandMark(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EstateVal PK', style: ts(20, w: FontWeight.w700)),
                      Text('Week 1 - setup & shared widgets', style: ts(13, color: context.muted)),
                    ],
                  ),
                ),
              ],
            ),

            _section(
              'Colours',
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in const [
                    ('primary', AppColors.primary),
                    ('primaryDark', AppColors.primaryDark),
                    ('primarySoft', AppColors.primarySoft),
                    ('accent', AppColors.accent),
                    ('danger', AppColors.danger),
                    ('mint', AppColors.mint),
                  ])
                    Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: c.$2,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: context.line),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(c.$1, style: ts(10, color: context.muted)),
                      ],
                    ),
                ],
              ),
            ),

            _section(
              'Typography',
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Heading 24', style: ts(24, w: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('Title 17', style: ts(17, w: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('Body 15 - the quick brown fox', style: ts(15)),
                    const SizedBox(height: 6),
                    Text('Muted caption 12', style: ts(12, color: context.muted)),
                  ],
                ),
              ),
            ),

            _section(
              'Buttons',
              Column(
                children: [
                  PrimaryButton(label: 'Primary button', onPressed: () => toast(context, 'Primary tapped')),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Outlined with icon',
                    icon: Icons.favorite_border_rounded,
                    outlined: true,
                    onPressed: () => toast(context, 'Outlined tapped'),
                  ),
                  const SizedBox(height: 10),
                  const PrimaryButton(label: 'Disabled', onPressed: null),
                ],
              ),
            ),

            _section(
              'Text fields + validators',
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Email',
                      hint: 'you@example.com',
                      controller: _emailCtrl,
                      keyboard: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Password',
                      hint: 'At least 6 characters',
                      controller: _passCtrl,
                      obscure: true,
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: 'Validate form',
                      onPressed: () {
                        final ok = _formKey.currentState!.validate();
                        toast(context, ok ? 'Form is valid' : 'Fix the errors above');
                      },
                    ),
                  ],
                ),
              ),
            ),

            _section(
              'Pickers & stepper',
              Column(
                children: [
                  PickerField<String>(
                    label: 'City',
                    value: _city,
                    items: kCities,
                    display: (s) => s,
                    onChanged: (v) => setState(() {
                      _city = v;
                      _area = null;
                    }),
                  ),
                  const SizedBox(height: 14),
                  PickerField<String>(
                    label: 'Area',
                    hint: 'Select area',
                    value: _area,
                    items: kAreas[_city]!,
                    display: (s) => s,
                    onChanged: (v) => setState(() => _area = v),
                  ),
                  const SizedBox(height: 14),
                  StepperField(
                    label: 'Bedrooms',
                    value: _beds,
                    onChanged: (v) => setState(() => _beds = v),
                  ),
                ],
              ),
            ),

            _section(
              'Chips, tags & specs',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < _chipLabels.length; i++)
                        PillChip(label: _chipLabels[i], selected: _chip == i, onTap: () => setState(() => _chip = i)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 14,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: const [
                      Tag('Featured'),
                      SpecChip(Icons.bed_rounded, '4 Beds'),
                      SpecChip(Icons.bathtub_outlined, '3 Baths'),
                      SpecChip(Icons.square_foot_rounded, '10 Marla'),
                    ],
                  ),
                ],
              ),
            ),

            _section(
              'PKR formatters',
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Amount in PKR',
                      controller: _priceCtrl,
                      keyboard: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    Text(formatPkr(price), style: ts(22, w: FontWeight.w700, color: AppColors.primary)),
                    const SizedBox(height: 4),
                    Text(formatPkrLong(price), style: ts(13, color: context.muted)),
                  ],
                ),
              ),
            ),

            _section(
              'Cards, dialogs & empty state',
              Column(
                children: [
                  AppCard(
                    shadow: true,
                    onTap: () => toast(context, 'Card tapped'),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_rounded, color: context.muted),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Tappable card with shadow', style: ts(14, w: FontWeight.w500))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Show confirm dialog',
                    outlined: true,
                    color: AppColors.danger,
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: 'Delete item?',
                        message: 'This is only a demo dialog.',
                        confirmLabel: 'Delete',
                        danger: true,
                      );
                      if (!mounted) return;
                      toast(context, ok ? 'Confirmed' : 'Cancelled');
                    },
                  ),
                  const SizedBox(height: 10),
                  AppCard(
                    child: EmptyState(
                      icon: Icons.bookmark_border_rounded,
                      title: 'Nothing saved yet',
                      message: 'Properties you save will show up here.',
                      actionLabel: 'Browse listings',
                      onAction: () => toast(context, 'Browse tapped'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
