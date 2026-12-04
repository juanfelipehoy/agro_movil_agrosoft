import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final String? imageAsset;
  final double imageOpacity;

  const AppBackground({
    super.key,
    required this.child,
    this.imageAsset,
    this.imageOpacity = 0.38,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [
                      AppTheme.darkBg,
                      Color(0xFF0A1B13),
                      Color(0xFF06100C),
                    ]
                  : const [
                      AppTheme.lightBg,
                      Color(0xFFE8F2E6),
                      Color(0xFFF6FAF4),
                    ],
            ),
          ),
        ),
        if (imageAsset != null)
          Positioned.fill(
            child: Image.asset(
              imageAsset!,
              fit: BoxFit.cover,
              color: Colors.black.withValues(alpha: imageOpacity),
              colorBlendMode: BlendMode.darken,
            ),
          ),
        Positioned(
          top: -120,
          right: -100,
          child: _Glow(
            color: dark ? AppTheme.mint : AppTheme.primary,
            size: 320,
            opacity: dark ? 0.16 : 0.12,
          ),
        ),
        Positioned(
          bottom: -140,
          left: -120,
          child: _Glow(
            color: dark ? AppTheme.lime : AppTheme.lightGreen,
            size: 340,
            opacity: dark ? 0.10 : 0.10,
          ),
        ),
        child,
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _Glow({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
