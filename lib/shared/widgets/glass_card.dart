import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final double blur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.onTap,
    this.gradient,
    this.color,
    this.borderColor,
    this.radius = 22,
    this.blur = 16,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final baseColor = color ??
        (dark
            ? AppTheme.darkSurface.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.78));
    final border = borderColor ??
        (dark ? Colors.white.withValues(alpha: 0.08) : AppTheme.lightBorder);

    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              splashColor: AppTheme.mint.withValues(alpha: 0.08),
              highlightColor: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  color: gradient == null ? baseColor : null,
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: border),
                ),
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
