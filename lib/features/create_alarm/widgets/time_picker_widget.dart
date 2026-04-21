import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class TimePickerWidget extends StatefulWidget {
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const TimePickerWidget({
    super.key,
    required this.initialTime,
    required this.onTimeChanged,
  });

  @override
  State<TimePickerWidget> createState() => _TimePickerWidgetState();
}

class _TimePickerWidgetState extends State<TimePickerWidget> {
  late int _hour;
  late int _minute;
  late bool _isAm;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hourOfPeriod == 0
        ? 12
        : widget.initialTime.hourOfPeriod;
    _minute = widget.initialTime.minute;
    _isAm = widget.initialTime.period == DayPeriod.am;
    _hourController = FixedExtentScrollController(initialItem: _hour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _notify() {
    int hour24 = _isAm ? (_hour == 12 ? 0 : _hour) : (_hour == 12 ? 12 : _hour + 12);
    widget.onTimeChanged(TimeOfDay(hour: hour24, minute: _minute));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Wheel(
            controller: _hourController,
            itemCount: 12,
            labelBuilder: (i) => (i + 1).toString().padLeft(2, '0'),
            onChanged: (i) {
              _hour = i + 1;
              _notify();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle)),
                const SizedBox(height: 10),
                Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle)),
              ],
            ),
          ),
          _Wheel(
            controller: _minuteController,
            itemCount: 60,
            labelBuilder: (i) => i.toString().padLeft(2, '0'),
            onChanged: (i) {
              _minute = i;
              _notify();
            },
          ),
          const SizedBox(width: 24),
          _AmPmSelector(
            isAm: _isAm,
            onChanged: (isAm) {
              setState(() => _isAm = isAm);
              _notify();
            },
          ),
        ],
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int itemCount;
  final String Function(int) labelBuilder;
  final ValueChanged<int> onChanged;

  const _Wheel({
    required this.controller,
    required this.itemCount,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 60,
        physics: const FixedExtentScrollPhysics(),
        perspective: 0.003,
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (ctx, i) {
            final isSelected = controller.selectedItem == i;
            return Center(
              child: Text(
                labelBuilder(i),
                style: TextStyle(
                  fontSize: isSelected ? 52 : 36,
                  fontWeight: FontWeight.w300,
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textDisabled,
                ),
              ),
            );
          },
          childCount: itemCount,
        ),
      ),
    );
  }
}

class _AmPmSelector extends StatelessWidget {
  final bool isAm;
  final ValueChanged<bool> onChanged;

  const _AmPmSelector({required this.isAm, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _PeriodButton(label: 'AM', selected: isAm, onTap: () => onChanged(true)),
        const SizedBox(height: 8),
        _PeriodButton(label: 'PM', selected: !isAm, onTap: () => onChanged(false)),
      ],
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.textPrimary : AppColors.textDisabled,
          decoration: selected ? TextDecoration.underline : null,
          decorationColor: AppColors.accent,
        ),
      ),
    );
  }
}
