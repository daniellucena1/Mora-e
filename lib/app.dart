import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/alarm_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/alarms/screens/alarms_screen.dart';
import 'features/alarm_ringing/screens/alarm_ringing_screen.dart';
import 'features/create_alarm/screens/create_alarm_screen.dart';
import 'features/scan/screens/scan_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class MoraeApp extends StatefulWidget {
  const MoraeApp({super.key});

  @override
  State<MoraeApp> createState() => _MoraeAppState();
}

class _MoraeAppState extends State<MoraeApp> {
  StreamSubscription<AlarmSettings>? _ringSubscription;

  @override
  void initState() {
    super.initState();
    _ringSubscription = Alarm.ringStream.stream.listen(_onAlarmRing);
  }

  @override
  void dispose() {
    _ringSubscription?.cancel();
    super.dispose();
  }

  void _onAlarmRing(AlarmSettings settings) {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/ringing',
      (route) => route.isFirst,
      arguments: settings,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AlarmProvider()..load(),
      child: MaterialApp(
        title: "Mora'e",
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        navigatorKey: navigatorKey,
        initialRoute: '/',
        routes: {
          '/': (_) => const AlarmsScreen(),
          '/create': (_) => const CreateAlarmScreen(),
          '/scan': (_) => const ScanScreen(),
          '/ringing': (_) => const AlarmRingingScreen(),
        },
      ),
    );
  }
}
