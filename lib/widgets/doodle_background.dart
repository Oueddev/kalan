import 'package:flutter/material.dart';

import '../theme.dart';

class DoodleBackground extends StatelessWidget {
  final Widget child;
  const DoodleBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF0E120F) : kCream,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: dark ? 0.05 : 0.08,
                child: Image.asset(
                  'assets/img/doodle.jpg',
                  fit: BoxFit.cover,
                  repeat: ImageRepeat.repeat,
                  filterQuality: FilterQuality.low,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class KalanCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const KalanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? (dark ? const Color(0xFF17201A) : Colors.white);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: dark ? const Color(0xFF223028) : const Color(0xFFEDEBE3),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
