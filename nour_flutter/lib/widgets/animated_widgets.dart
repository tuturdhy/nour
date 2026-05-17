import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Gently floats a widget up and down
class FloatingWidget extends StatefulWidget {
  final Widget child;
  final int durationSeconds;
  final double yOffset;

  const FloatingWidget({
    Key? key,
    required this.child,
    this.durationSeconds = 3,
    this.yOffset = 8,
  }) : super(key: key);

  @override
  State<FloatingWidget> createState() => _FloatingWidgetState();
}

class _FloatingWidgetState extends State<FloatingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.durationSeconds),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: widget.yOffset).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -_anim.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Pulsing glow effect
class PulseGlowWidget extends StatefulWidget {
  final Widget child;
  final Color glowColor;

  const PulseGlowWidget({
    Key? key,
    required this.child,
    required this.glowColor,
  }) : super(key: key);

  @override
  State<PulseGlowWidget> createState() => _PulseGlowWidgetState();
}

class _PulseGlowWidgetState extends State<PulseGlowWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.glowColor.withOpacity(_anim.value * 0.4),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}
