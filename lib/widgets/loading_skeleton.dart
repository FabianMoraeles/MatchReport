import 'package:flutter/material.dart';

import '../theme/mg_colors.dart';

/// Caja con animación shimmer para los esqueletos de carga.
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 8,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final dx = (_ctrl.value * 2 - 1) * 1.6;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + dx, 0),
              end: Alignment(1 + dx, 0),
              colors: [mg.sk1, mg.sk2, mg.sk1],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}

/// Esqueleto de carga inicial (replica el layout del Home).
class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(width: 120, height: 14, radius: 6),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: ShimmerBox(height: 108, radius: 18)),
              SizedBox(width: 12),
              Expanded(child: ShimmerBox(height: 108, radius: 18)),
            ],
          ),
          const SizedBox(height: 28),
          const ShimmerBox(width: 140, height: 14, radius: 6),
          const SizedBox(height: 16),
          const ShimmerBox(height: 72, radius: 14),
          const SizedBox(height: 12),
          const ShimmerBox(height: 72, radius: 14),
          const SizedBox(height: 12),
          const ShimmerBox(height: 72, radius: 14),
        ],
      ),
    );
  }
}
