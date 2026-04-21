import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/alarm_model.dart';
import '../../../core/providers/alarm_provider.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/alarm_card.dart';
import '../../create_alarm/screens/create_alarm_screen.dart';

class AlarmsScreen extends StatefulWidget {
  const AlarmsScreen({super.key});

  @override
  State<AlarmsScreen> createState() => _AlarmsScreenState();
}

class _AlarmsScreenState extends State<AlarmsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PermissionService.requestAll(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateAlarmScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<AlarmProvider>(
      builder: (context, provider, _) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header(provider: provider)),
            if (provider.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.alarms.isEmpty)
              SliverFillRemaining(child: _EmptyState())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AlarmCard(
                        alarm: provider.alarms[i],
                        onTap: () => _openEdit(provider.alarms[i]),
                        onToggle: (_) => provider.toggle(provider.alarms[i].id),
                      ),
                    ),
                    childCount: provider.alarms.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _openEdit(AlarmModel alarm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateAlarmScreen(existingAlarm: alarm),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AlarmProvider provider;
  const _Header({required this.provider});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour < 12 ? 'AM' : 'PM';
    final next = provider.nextAlarm;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.nightlight_round,
                  color: AppColors.accent, size: 28),
              const SizedBox(width: 8),
              Text(
                "Mora'e",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'HORÁRIO ATUAL',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$hour:$minute',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(fontSize: 64),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10, left: 6),
                child: Text(period,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
          if (next != null)
            Text(
              _nextAlarmText(next),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }

  String _nextAlarmText(AlarmModel alarm) {
    final diff = alarm.nextDateTime.difference(DateTime.now());
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return 'Próximo alarme em ${hours}h ${minutes}m';
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.alarm_off, size: 64, color: AppColors.textDisabled),
          const SizedBox(height: 16),
          Text(
            'Nenhum alarme cadastrado',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Toque no + para adicionar',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
