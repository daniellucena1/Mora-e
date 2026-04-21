import 'package:flutter/material.dart';
import '../../../core/models/alarm_model.dart';
import '../../../core/theme/app_colors.dart';

class AlarmCard extends StatelessWidget {
  final AlarmModel alarm;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  const AlarmCard({
    super.key,
    required this.alarm,
    required this.onTap,
    required this.onToggle,
  });

  String get _timeText {
    final h = alarm.time.hourOfPeriod.toString().padLeft(2, '0');
    final m = alarm.time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get _period => alarm.time.period == DayPeriod.am ? 'AM' : 'PM';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _timeText,
                            style: textTheme.displayLarge?.copyWith(
                              fontSize: 52,
                              color: alarm.isEnabled
                                  ? AppColors.textPrimary
                                  : AppColors.textDisabled,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10, left: 6),
                            child: Text(
                              _period,
                              style: textTheme.titleMedium?.copyWith(
                                color: alarm.isEnabled
                                    ? AppColors.textSecondary
                                    : AppColors.textDisabled,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (alarm.label.isNotEmpty)
                        Text(
                          alarm.label,
                          style: textTheme.bodyMedium?.copyWith(
                            color: alarm.isEnabled
                                ? AppColors.textSecondary
                                : AppColors.textDisabled,
                          ),
                        ),
                    ],
                  ),
                ),
                Switch(
                  value: alarm.isEnabled,
                  onChanged: onToggle,
                ),
              ],
            ),
            if (alarm.repeats) ...[
              const SizedBox(height: 16),
              _DaySelector(repeatDays: alarm.repeatDays),
            ],
          ],
        ),
      ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  final List<bool> repeatDays;
  static const _labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  const _DaySelector({required this.repeatDays});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final active = repeatDays[i];
        return Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : AppColors.surfaceVariant,
            shape: BoxShape.circle,
          ),
          child: Text(
            _labels[i],
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textDisabled,
            ),
          ),
        );
      }),
    );
  }
}
