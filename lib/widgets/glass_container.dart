import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final Color backgroundColor;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final double opacity; 

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.all(20.0),
    this.blur = 15.0,
    this.backgroundColor = Colors.white,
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
        boxShadow: boxShadow ?? [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 1,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor.withOpacity(opacity),
              borderRadius: BorderRadius.circular(borderRadius),
              border: border ?? Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
            ),
            child: child,
          ),
        ),
        ),
      ),
    );
  }
}

class AnimatedLiquidBackground extends StatefulWidget {
  const AnimatedLiquidBackground({Key? key}) : super(key: key);

  @override
  State<AnimatedLiquidBackground> createState() => _AnimatedLiquidBackgroundState();
}

class _AnimatedLiquidBackgroundState extends State<AnimatedLiquidBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(seconds: 10))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF027DFD).withOpacity(0.1 + (_controller.value * 0.1)),
                const Color(0xFF7C5CBF).withOpacity(0.1 + ((1 - _controller.value) * 0.1)),
                const Color(0xFF00B87A).withOpacity(0.05 + (_controller.value * 0.05)),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -100 + (_controller.value * 15),
                left: -50 + (_controller.value * 15),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF027DFD).withOpacity(0.15),
                  ),
                ),
              ),
              Positioned(
                bottom: -50 + ((1 - _controller.value) * 15),
                right: -100 + ((1 - _controller.value) * 15),
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF7C5CBF).withOpacity(0.1),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
