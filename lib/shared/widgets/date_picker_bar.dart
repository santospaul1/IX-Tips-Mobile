import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';

class DatePickerBar extends StatelessWidget {
  final String selectedDate; // 'YYYY-MM-DD'
  final ValueChanged<String> onDateChanged;
  final List<Widget> trailing;

  const DatePickerBar({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.trailing = const [],
  });

  Future<void> _pickDate(BuildContext context) async {
    final initial = DateTime.tryParse(selectedDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 14)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.blue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      onDateChanged(DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dt = DateTime.tryParse(selectedDate);
    final label = dt != null ? DateFormat('EEE, MMM d').format(dt) : selectedDate;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _pickDate(context),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: AppColors.blue),
                    const SizedBox(width: 8),
                    Text(label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down, color: AppColors.blue),
                  ],
                ),
              ),
            ),
          ),
          ...trailing.map((w) => Padding(padding: const EdgeInsets.only(left: 8), child: w)),
        ],
      ),
    );
  }
}
