import 'package:flutter/material.dart';

class NeoContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final Color backgroundColor;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final double opacity;

  const NeoContainer({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.all(20.0),
    this.blur = 15.0,
    this.backgroundColor = const Color(0xFFFDFDF8),
    this.opacity = 0.2,
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: boxShadow ??
              [
                const BoxShadow(
                  color: Color(0xFF111111),
                  blurRadius: 0,
                  spreadRadius: 0,
                  offset: Offset(6, 6),
                )
              ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              // Keep surfaces fully solid to avoid any gray overlay artifacts.
              color: backgroundColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: border ?? Border.all(color: const Color(0xFF111111), width: 2.4),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class NeoBackground extends StatefulWidget {
  const NeoBackground({super.key});

  @override
  State<NeoBackground> createState() => _NeoBackgroundState();
}

class _NeoBackgroundState extends State<NeoBackground> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF4F1E8),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -22,
            left: -18,
            child: _accentBlock(const Color(0xFFFFD84D), 62),
          ),
          Positioned(
            right: 32,
            top: 140,
            child: _accentBlock(const Color(0xFF63A5FF), 56),
          ),
          Positioned(
            bottom: 110,
            left: 36,
            child: _accentBlock(const Color(0xFFFF8F66), 48),
          ),
        ],
      ),
    );
  }

  Widget _accentBlock(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: const Color(0xFF111111), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF111111),
            offset: Offset(4, 4),
            blurRadius: 0,
          )
        ],
      ),
    );
  }
}

