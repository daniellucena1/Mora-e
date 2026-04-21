import 'package:alarm/alarm.dart';
import '../models/alarm_model.dart';

class AlarmService {
  static const _audioPath = 'assets/audio/alarm.mp3';

  Future<void> schedule(AlarmModel alarm) async {
    if (!alarm.isEnabled) return;
    await Alarm.set(
      alarmSettings: AlarmSettings(
        id: idFromString(alarm.id),
        dateTime: alarm.nextDateTime,
        assetAudioPath: _audioPath,
        loopAudio: true,
        vibrate: true,
        volume: 1.0,
        fadeDuration: 3.0,
        warningNotificationOnKill: true,
        androidFullScreenIntent: true,
        notificationSettings: NotificationSettings(
          title: alarm.label.isNotEmpty ? alarm.label : 'Alarme',
          body: 'Toque para dispensar',
          stopButton: 'Parar',
          icon: 'notification_icon',
        ),
      ),
    );
  }

  Future<void> cancel(String alarmId) async {
    await Alarm.stop(idFromString(alarmId));
  }

  Future<void> cancelAll(List<AlarmModel> alarms) async {
    for (final alarm in alarms) {
      await cancel(alarm.id);
    }
  }

  int idFromString(String id) =>
      id.replaceAll('-', '').hashCode.abs() % 2147483647;
}
