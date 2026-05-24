import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class FormDots extends StatelessWidget {
  final List<String> form; // ['W','D','L',...]

  const FormDots({super.key, required this.form});

  Color _color(String r) {
    switch (r.toUpperCase()) {
      case 'W':
        return AppColors.formW;
      case 'D':
        return AppColors.formD;
      default:
        return AppColors.formL;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: form
          .map((r) => Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(color: _color(r), shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    r.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontSize: 7, fontWeight: FontWeight.w800),
                  ),
                ),
              ))
          .toList(),
    );
  }
}
