import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/alarm_model.dart';
import '../../../core/providers/alarm_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/day_selector_widget.dart';
import '../widgets/qr_mission_widget.dart';
import '../widgets/time_picker_widget.dart';
import '../../scan/screens/scan_screen.dart';

class CreateAlarmScreen extends StatefulWidget {
  final AlarmModel? existingAlarm;

  const CreateAlarmScreen({super.key, this.existingAlarm});

  @override
  State<CreateAlarmScreen> createState() => _CreateAlarmScreenState();
}

class _CreateAlarmScreenState extends State<CreateAlarmScreen> {
  late TimeOfDay _time;
  late TextEditingController _labelController;
  late List<bool> _repeatDays;
  String? _qrCode;

  bool get _isEditing => widget.existingAlarm != null;

  @override
  void initState() {
    super.initState();
    final alarm = widget.existingAlarm;
    _time = alarm?.time ?? TimeOfDay.now();
    _labelController = TextEditingController(text: alarm?.label ?? '');
    _repeatDays = alarm?.repeatDays ?? List.filled(7, false);
    _qrCode = alarm?.qrCode;
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _assignQr() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const ScanScreen(mode: ScanMode.assign),
      ),
    );
    if (code != null && mounted) {
      setState(() => _qrCode = code);
    }
  }

  Future<void> _save() async {
    if (_qrCode == null || _qrCode!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Atribua um QR code ao alarme antes de salvar.'),
          backgroundColor: Color(0xFFCF6679),
        ),
      );
      return;
    }

    final provider = context.read<AlarmProvider>();
    final alarm = AlarmModel(
      id: widget.existingAlarm?.id ?? '',
      time: _time,
      label: _labelController.text.trim(),
      repeatDays: _repeatDays,
      isEnabled: true,
      qrCode: _qrCode!,
    );

    if (_isEditing) {
      await provider.update(alarm);
    } else {
      await provider.add(alarm);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (!_isEditing) return;
    await context.read<AlarmProvider>().delete(widget.existingAlarm!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    TimePickerWidget(
                      initialTime: _time,
                      onTimeChanged: (t) => setState(() => _time = t),
                    ),
                    const SizedBox(height: 24),
                    _LabelField(controller: _labelController),
                    const SizedBox(height: 12),
                    DaySelectorWidget(
                      selectedDays: _repeatDays,
                      onChanged: (days) => setState(() => _repeatDays = days),
                    ),
                    const SizedBox(height: 12),
                    QrMissionWidget(
                      qrCode: _qrCode,
                      onAssign: _assignQr,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.nightlight_round,
              color: AppColors.accent, size: 26),
          const SizedBox(width: 6),
          Text("Mora'e",
              style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: _delete,
            ),
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check_circle_outline),
          label: Text(_isEditing ? 'Salvar Alarme' : 'Criar Alarme'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _LabelField extends StatelessWidget {
  final TextEditingController controller;
  const _LabelField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('ALARM LABEL',
                style: Theme.of(context).textTheme.labelSmall),
          ),
          TextField(
            controller: controller,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
            ),
            decoration: const InputDecoration(
              hintText: 'Morning Ritual',
              hintStyle: TextStyle(color: AppColors.textDisabled),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
}
