import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../events/controllers/event_controller.dart';
import '../controllers/checklist_controller.dart';
import '../models/checklist_item.dart';

class ChecklistWidget extends ConsumerStatefulWidget {
  const ChecklistWidget({super.key});

  @override
  ConsumerState<ChecklistWidget> createState() => _ChecklistWidgetState();
}

class _ChecklistWidgetState extends ConsumerState<ChecklistWidget> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  String _formatDateLabel(DateTime date) {
    final weekDay = DateFormatter.formatWeekday(date);
    final formatted = DateFormatter.formatDate(date);
    return '${weekDay[0].toUpperCase()}${weekDay.substring(1)}, $formatted';
  }

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  String _apiDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _refresh() async {
    final date = _isToday ? null : _apiDate(_selectedDate);
    await ref.read(checklistControllerProvider.notifier).refresh(date: date);
  }

  void _goToPreviousDay() {
    setState(() {
      _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    });
    _refresh();
  }

  void _goToNextDay() {
    setState(() {
      _selectedDate = _selectedDate.add(const Duration(days: 1));
    });
    _refresh();
  }

  void _goToToday() {
    setState(() {
      _selectedDate = DateTime.now();
    });
    _refresh();
  }

  /// Map activity type to the corresponding route
  String _eventTypeToRoute(String eventType) {
    switch (eventType) {
      case 'feeding':
        return '/feeding';
      case 'sleep':
        return '/sleep';
      case 'diaper':
        return '/diaper';
      case 'bath':
        return '/bath';
      case 'appointment':
        return '/appointment';
      case 'vaccination':
        return '/vaccination';
      case 'medication':
        return '/medication';
      default:
        return '/feeding';
    }
  }

  /// Map Portuguese activity names to backend event type enum
  String _toEventType(String activity) {
    switch (activity.toLowerCase()) {
      case 'alimentação':
      case 'alimentacao':
      case 'mamadeira':
        return 'feeding';
      case 'sono':
        return 'sleep';
      case 'fralda':
        return 'diaper';
      case 'banho':
        return 'bath';
      case 'consulta':
        return 'appointment';
      case 'vacina':
        return 'vaccination';
      case 'medicação':
      case 'medicacao':
        return 'medication';
      default:
        return activity; // already in English
    }
  }

  /// Navigate to the registration screen for this checklist item
  Future<void> _openRegistrationScreen(ChecklistItem item) async {
    final activity = item.activityType ?? item.eventType ?? 'other';
    final eventType = _toEventType(activity);
    final route = _eventTypeToRoute(eventType);

    // Pass routineId via GoRouter extra so the event gets linked to the routine
    await context.push(route, extra: item.routineId);

    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _deleteEvent(ChecklistItem item) async {
    if (item.eventId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir agendamento'),
        content: const Text('Deseja realmente excluir este agendamento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await ref
            .read(eventControllerProvider.notifier)
            .deleteEvent(item.eventId!);
        await _refresh();
      } catch (_) {}
    }
  }

  IconData _eventTypeIcon(String activityType) {
    switch (activityType) {
      case 'feeding':
        return Icons.breakfast_dining;
      case 'sleep':
        return Icons.bedtime;
      case 'diaper':
        return Icons.baby_changing_station;
      case 'bath':
        return Icons.bathtub;
      case 'vaccination':
        return Icons.vaccines;
      case 'appointment':
        return Icons.medical_services;
      case 'medication':
        return Icons.medication;
      default:
        return Icons.check_circle_outline;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'missed':
        return AppColors.error;
      default:
        return AppColors.textGray;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle;
      case 'pending':
        return Icons.access_time;
      case 'missed':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Concluído';
      case 'pending':
        return 'Pendente';
      case 'missed':
        return 'Não realizado';
      default:
        return status;
    }
  }

  String _activityLabel(String activityType) {
    switch (activityType) {
      case 'feeding':
        return 'Alimentação';
      case 'sleep':
        return 'Sono';
      case 'diaper':
        return 'Fralda';
      case 'bath':
        return 'Banho';
      case 'vaccination':
        return 'Vacina';
      case 'appointment':
        return 'Consulta';
      case 'medication':
        return 'Medicação';
      default:
        return activityType;
    }
  }

  @override
  Widget build(BuildContext context) {
    final checklistAsync = ref.watch(checklistControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date header with navigation
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppColors.lilacDark),
                onPressed: _goToPreviousDay,
                tooltip: 'Dia anterior',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: _isToday ? null : _goToToday,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.today, color: AppColors.lilacDark, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        _isToday
                            ? 'Hoje - ${_formatDateLabel(_selectedDate)}'
                            : _formatDateLabel(_selectedDate),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: AppColors.lilacDark),
                onPressed: _goToNextDay,
                tooltip: 'Próximo dia',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        ),
        // "Hoje" button when not on current day
        if (!_isToday)
          Center(
            child: TextButton.icon(
              onPressed: _goToToday,
              icon: const Icon(Icons.today, size: 16),
              label: const Text('Voltar para hoje'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.lilacDark,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 32),
              ),
            ),
          ),
        // Checklist items
        Expanded(
          child: checklistAsync.when(
            data: (checklist) {
              if (checklist.items.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.checklist,
                            size: 48, color: AppColors.textGray),
                        SizedBox(height: 12),
                        Text(
                          'Nenhuma atividade programada para hoje',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final routineItems = checklist.items
                  .where((item) => item.scheduledTime != null)
                  .toList()
                ..sort((a, b) =>
                    a.scheduledTime!.compareTo(b.scheduledTime!));

              final unscheduledItems = checklist.items
                  .where((item) => item.scheduledTime == null)
                  .toList();

              final sortedItems = [...routineItems, ...unscheduledItems];

              return RefreshIndicator(
                onRefresh: _refresh,
                color: AppColors.lilacDark,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: sortedItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final item = sortedItems[index];
                    return _buildChecklistItem(item);
                  },
                ),
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.lilacDark),
            ),
            error: (error, stackTrace) {
              debugPrint('Checklist error: $error');
              debugPrint('Checklist stack: $stackTrace');
              return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(
                      'Erro ao carregar checklist\n$error',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _refresh,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChecklistItem(ChecklistItem item) {
    final statusColor = _statusColor(item.status);
    final rawActivity = item.activityType ?? item.eventType ?? 'other';
    final eventType = _toEventType(rawActivity);
    final isPending = item.status == 'pending';

    return Card(
      elevation: 0,
      color: AppColors.lightGray,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: isPending ? () => _openRegistrationScreen(item) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Activity icon
            CircleAvatar(
              backgroundColor: AppColors.lilac.withOpacity(0.2),
              radius: 18,
              child: Icon(
                _eventTypeIcon(eventType),
                color: AppColors.lilacDark,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Activity info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _activityLabel(eventType),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (item.scheduledTime != null)
                    Text(
                      item.scheduledTime!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGray,
                      ),
                    ),
                ],
              ),
            ),
            // Status indicator
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _statusIcon(item.status),
                  color: statusColor,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  _statusLabel(item.status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                ),
                if (isPending && item.eventId != null) ...[
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _deleteEvent(item),
                    child: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
