import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// "Fit" in black + "Buddy" in lime, as in the Figma logo.
class FitBuddyLogo extends StatelessWidget {
  const FitBuddyLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      height: 1,
    );
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: 'Fit', style: style.copyWith(color: AppColors.black)),
        TextSpan(
          text: 'Buddy',
          style: style.copyWith(
            color: AppColors.lime,
            shadows: const [
              Shadow(color: AppColors.black, offset: Offset(1.5, 1.5)),
            ],
          ),
        ),
      ]),
    );
  }
}
