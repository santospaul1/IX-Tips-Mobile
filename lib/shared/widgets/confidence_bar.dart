import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ConfidenceBar extends StatelessWidget {
  final double value; // 0-100
  final double width;
  final double height;

  const ConfidenceBar({
    super.key,
    required this.value,
    this.width = 76,
    this.height = 16,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (value.clamp(0, 100) / 100);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
          FractionallySizedBox(
            widthFactor: pct,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ),
          Center(
            child: Text(
              '${value.toStringAsFixed(0)}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                shadows: [Shadow(color: Colors.black45, blurRadius: 2)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
