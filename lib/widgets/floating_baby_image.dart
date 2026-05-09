import 'package:flutter/material.dart';
import 'dart:math' as math;

class FloatingBabyImage extends StatefulWidget {
  final int week;
  final double size;

  const FloatingBabyImage({
    super.key,
    required this.week,
    this.size = 175, // Increased size by ~25% from original 140
  });

  @override
  State<FloatingBabyImage> createState() => _FloatingBabyImageState();
}

class _FloatingBabyImageState extends State<FloatingBabyImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 4000), // Slower for a very calm feel
      vsync: this,
    )..repeat(reverse: true);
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
        // Semicircular arc motion (gentle smile-shaped curve)
        // Moves horizontally from 8 to -8 and vertically down by 6 in the middle
        final double xOffset = 8 * math.cos(_controller.value * math.pi);
        final double yOffset = 6 * math.sin(_controller.value * math.pi);
        
        return Transform.translate(
          offset: Offset(xOffset, yOffset),
          child: child,
        );
      },
      child: Image.asset(
        'assets/images/week_${widget.week.clamp(1, 40)}.png',
        height: widget.size,
        width: widget.size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.child_care_rounded,
          color: Colors.white,
          size: 60,
        ),
      ),
    );
  }
}
