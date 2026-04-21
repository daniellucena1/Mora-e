import 'dart:convert';
import 'package:flutter/material.dart';

class AlarmModel {
  final String id;
  final TimeOfDay time;
  final String label;
  final List<bool> repeatDays; // index 0=Sun, 1=Mon ... 6=Sat
  final bool isEnabled;
  final String qrCode;

  const AlarmModel({
    required this.id,
    required this.time,
    required this.label,
    required this.repeatDays,
    required this.isEnabled,
    required this.qrCode,
  });

  AlarmModel copyWith({
    String? id,
    TimeOfDay? time,
    String? label,
    List<bool>? repeatDays,
    bool? isEnabled,
    String? qrCode,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      time: time ?? this.time,
      label: label ?? this.label,
      repeatDays: repeatDays ?? this.repeatDays,
      isEnabled: isEnabled ?? this.isEnabled,
      qrCode: qrCode ?? this.qrCode,
    );
  }

  bool get repeats => repeatDays.any((d) => d);

  DateTime get nextDateTime {
    final now = DateTime.now();
    var candidate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    if (!repeats) return candidate;
    for (var i = 0; i < 7; i++) {
      final weekday = candidate.weekday % 7; // 0=Sun
      if (repeatDays[weekday]) return candidate;
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': time.hour,
        'minute': time.minute,
        'label': label,
        'repeatDays': repeatDays,
        'isEnabled': isEnabled,
        'qrCode': qrCode,
      };

  factory AlarmModel.fromJson(Map<String, dynamic> json) => AlarmModel(
        id: json['id'] as String,
        time: TimeOfDay(
          hour: json['hour'] as int,
          minute: json['minute'] as int,
        ),
        label: json['label'] as String,
        repeatDays: List<bool>.from(json['repeatDays'] as List),
        isEnabled: json['isEnabled'] as bool,
        qrCode: (json['qrCode'] as String?) ?? '',
      );

  static String encodeList(List<AlarmModel> alarms) =>
      jsonEncode(alarms.map((a) => a.toJson()).toList());

  static List<AlarmModel> decodeList(String source) =>
      (jsonDecode(source) as List)
          .map((e) => AlarmModel.fromJson(e as Map<String, dynamic>))
          .toList();
}
