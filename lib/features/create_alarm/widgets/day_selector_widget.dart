import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class DaySelectorWidget extends StatelessWidget {
  final List<bool> selectedDays;
  final ValueChanged<List<bool>> onChanged;

  const DaySelectorWidget({
    super.key,
    required this.selectedDays,
    required this.onChanged,
  });

  static const _labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  bool get _isDaily => selectedDays.every((d) => d);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('REPEAT DAYS',
                  style: Theme.of(context).textTheme.labelSmall),
              GestureDetector(
                onTap: () {
                  final all = !_isDaily;
                  onChanged(List.filled(7, all));
                },
                child: Text(
                  _isDaily ? 'Daily' : 'Custom',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.accent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final active = selectedDays[i];
              return GestureDetector(
                onTap: () {
                  final updated = List<bool>.from(selectedDays);
                  updated[i] = !updated[i];
                  onChanged(updated);
                },
                child: Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.textDisabled,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
