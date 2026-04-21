import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/alarm_model.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';

class AlarmProvider extends ChangeNotifier {
  final _storage = StorageService();
  final _service = AlarmService();
  final _uuid = const Uuid();

  List<AlarmModel> _alarms = [];
  bool _isLoading = false;

  List<AlarmModel> get alarms => List.unmodifiable(_alarms);
  bool get isLoading => _isLoading;

  AlarmModel? get nextAlarm {
    final enabled = _alarms.where((a) => a.isEnabled).toList()
      ..sort((a, b) => a.nextDateTime.compareTo(b.nextDateTime));
    return enabled.isEmpty ? null : enabled.first;
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _alarms = await _storage.loadAlarms();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> add(AlarmModel alarm) async {
    final newAlarm = alarm.copyWith(id: _uuid.v4());
    _alarms.add(newAlarm);
    await _persist();
    if (newAlarm.isEnabled) await _service.schedule(newAlarm);
  }

  Future<void> update(AlarmModel alarm) async {
    final index = _alarms.indexWhere((a) => a.id == alarm.id);
    if (index == -1) return;
    await _service.cancel(alarm.id);
    _alarms[index] = alarm;
    await _persist();
    if (alarm.isEnabled) await _service.schedule(alarm);
  }

  Future<void> delete(String id) async {
    await _service.cancel(id);
    _alarms.removeWhere((a) => a.id == id);
    await _persist();
  }

  Future<void> toggle(String id) async {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final updated = _alarms[index].copyWith(
      isEnabled: !_alarms[index].isEnabled,
    );
    _alarms[index] = updated;
    await _persist();
    if (updated.isEnabled) {
      await _service.schedule(updated);
    } else {
      await _service.cancel(id);
    }
  }

  Future<void> _persist() async {
    await _storage.saveAlarms(_alarms);
    notifyListeners();
  }
}
