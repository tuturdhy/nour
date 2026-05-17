import 'package:flutter/material.dart';

class SoftCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double padding;
  final VoidCallback? onTap;

  const SoftCard({
    Key? key,
    required this.child,
    this.color,
    this.padding = 16,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
