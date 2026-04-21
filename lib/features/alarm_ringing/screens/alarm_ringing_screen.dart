import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/models/alarm_model.dart';
import '../../../core/providers/alarm_provider.dart';
import '../../../core/services/alarm_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../scan/screens/scan_screen.dart';

class AlarmRingingScreen extends StatefulWidget {
  const AlarmRingingScreen({super.key});

  @override
  State<AlarmRingingScreen> createState() => _AlarmRingingScreenState();
}

class _AlarmRingingScreenState extends State<AlarmRingingScreen> {
  static const _volumeChannel = MethodChannel('com.alarmy.alarmy/volume');

  AlarmSettings? _settings;
  AlarmModel? _alarm;
  final _service = AlarmService();
  bool _resolved = false;

  @override
  void initState() {
    super.initState();
    _volumeChannel.invokeMethod('lockVolume');
  }

  @override
  void dispose() {
    _volumeChannel.invokeMethod('unlockVolume');
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolved) return;
    _resolved = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is AlarmSettings) {
      _settings = args;
      _alarm = context
          .read<AlarmProvider>()
          .alarms
          .cast<AlarmModel?>()
          .firstWhere(
            (a) => _service.idFromString(a!.id) == args.id,
            orElse: () => null,
          );
    }
  }

  Future<void> _dismiss() async {
    if (_settings == null) return;

    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ScanScreen(
          mode: ScanMode.dismiss,
          expectedCode: _alarm?.qrCode,
        ),
      ),
    );
    if (code == null) return; // usuário não completou o scan

    await Alarm.stop(_settings!.id);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour < 12 ? 'AM' : 'PM';
    final label = _alarm?.label.isNotEmpty == true
        ? _alarm!.label
        : (_settings?.notificationSettings.title ?? 'Alarme');

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.alarm, size: 80, color: AppColors.accent),
                  const SizedBox(height: 24),
                  Text(
                    '$hour:$minute $period',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 64),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _dismiss,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Escanear QR para dispensar'),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
