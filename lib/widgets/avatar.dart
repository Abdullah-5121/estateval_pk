import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';

/// The user's profile picture, or their initials on a gradient when there is none.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.size = 48, this.ring = true});
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final photo = context.select<AppState, Uint8List?>((s) => s.photoBytes);
    final initials = context.select<AppState, String>((s) => s.initials);
    final inner = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: photo == null ? AppColors.brand : null,
        image: photo == null
            ? null
            : DecorationImage(image: MemoryImage(photo), fit: BoxFit.cover),
      ),
      child: photo == null ? Text(initials, style: ts(size * 0.36, w: FontWeight.w700, color: Colors.white)) : null,
    );
    if (!ring) return inner;
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [AppColors.accent, AppColors.primaryBright])),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, color: context.solid),
        child: inner,
      ),
    );
  }
}
