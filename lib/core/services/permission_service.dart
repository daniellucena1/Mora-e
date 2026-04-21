import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<void> requestAll(BuildContext context) async {
    await Permission.notification.request();
    await Permission.camera.request();

    final scheduleStatus = await Permission.scheduleExactAlarm.status;
    if (!scheduleStatus.isGranted) {
      await Permission.scheduleExactAlarm.request();
    }

    // USE_FULL_SCREEN_INTENT: no Android 14+ é uma permissão especial
    // que precisa ser habilitada manualmente nas configurações do sistema.
    final systemAlertStatus = await Permission.systemAlertWindow.status;
    if (!systemAlertStatus.isGranted && context.mounted) {
      await _showFullScreenIntentDialog(context);
    }
  }

  static Future<void> _showFullScreenIntentDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C2E),
        title: const Text(
          'Permissão necessária',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Para que o alarme apareça na tela quando o celular estiver bloqueado, '
          'é necessário permitir "Exibir sobre outros apps" nas configurações.',
          style: TextStyle(color: Color(0xFF9E9EBC)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Agora não',
                style: TextStyle(color: Color(0xFF9E9EBC))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abrir configurações',
                style: TextStyle(color: Color(0xFF8B8BF8))),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await openAppSettings();
    }
  }
}
