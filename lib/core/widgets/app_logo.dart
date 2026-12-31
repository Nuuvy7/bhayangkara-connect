import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Logo lingkaran Navy-Gold dengan ikon perisai (identitas Bhayangkara).
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.navySoft],
        ),
        border: Border.all(color: AppColors.gold, width: 2.5),
      ),
      child: Icon(Icons.shield_outlined, color: AppColors.gold, size: size * 0.5),
    );
  }
}
