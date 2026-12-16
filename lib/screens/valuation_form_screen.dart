import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/constants.dart';
import '../models/property.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import 'predicting_screen.dart';

class ValuationFormScreen extends StatefulWidget {
  const ValuationFormScreen({super.key});
  @override
  State<ValuationFormScreen> createState() => _ValuationFormScreenState();
}

class _ValuationFormScreenState extends State<ValuationFormScreen> {
  final _size = TextEditingController(text: '10');
  String _city = 'Lahore';
  late String _area = kAreas['Lahore']!.first;
  String _type = 'House';
  int _beds = 3;
  int _baths = 2;
  late AreaUnit _unit;

  @override
  void initState() {
    super.initState();
    _unit = context.read<AppState>().areaUnit;
  }

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  void _predict() {
    final size = double.tryParse(_size.text.trim());
    if (size == null || size <= 0) {
      toast(context, 'Enter a valid size');
      return;
    }
    if (size * _unit.toMarla > 400) {
      toast(context, 'Size looks too large (max 20 Kanal)');
      return;
    }
    final plot = _type == 'Plot';
    final input = PropertyInput(
      city: _city,
      area: _area,
      type: _type,
      bedrooms: plot ? 0 : _beds,
      bathrooms: plot ? 0 : _baths,
      size: size,
      unit: _unit,
    );
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PredictingScreen(input: input)));
  }

  @override
  Widget build(BuildContext context) {
    final plot = _type == 'Plot';
    return SafeArea(
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, kNavSpace + 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Valuate Property', style: ts(26, w: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Enter details to get an ML price estimate', style: ts(14, color: context.muted)),
              const SizedBox(height: 20),
              PickerField<String>(
                label: 'City',
                value: _city,
                items: kCities,
                display: (s) => s,
                onChanged: (v) => setState(() {
                  _city = v;
                  _area = kAreas[v]!.first;
                }),
              ),
              const SizedBox(height: 14),
              PickerField<String>(
                label: 'Area / Society',
                value: _area,
                items: kAreas[_city]!,
                display: (s) => s,
                onChanged: (v) => setState(() => _area = v),
              ),
              const SizedBox(height: 14),
              PickerField<String>(
                label: 'Property type',
                value: _type,
                items: kPropertyTypes,
                display: (s) => s,
                onChanged: (v) => setState(() => _type = v),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: StepperField(label: 'Bedrooms', value: _beds, enabled: !plot, onChanged: (v) => setState(() => _beds = v)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StepperField(label: 'Bathrooms', value: _baths, enabled: !plot, onChanged: (v) => setState(() => _baths = v)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Size', style: ts(12, w: FontWeight.w500, color: context.muted)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _size,
                      hint: '10',
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: context.softFill, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        for (final u in AreaUnit.values)
                          GestureDetector(
                            onTap: () => setState(() => _unit = u),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: _unit == u ? AppColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Text(u.label,
                                  style: ts(13, w: FontWeight.w600, color: _unit == u ? Colors.white : context.muted)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('1 Kanal = 20 Marla', style: ts(11, color: context.muted)),
              const SizedBox(height: 22),
              PrimaryButton(label: 'Predict Price', icon: Icons.auto_awesome_rounded, onPressed: _predict),
            ],
          ),
        ),
      ),
    );
  }
}
