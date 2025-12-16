import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Schedule List Screen - Shows all medication schedules
class ScheduleListScreen extends StatefulWidget {
  const ScheduleListScreen({super.key});

  static const routeName = '/schedule';

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  
  List<_ScheduleWithMedicine> _activeSchedules = [];
  List<_ScheduleWithMedicine> _completedSchedules = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final scheduleRepo = ScheduleRepository();
      final medicineRepo = MedicineRepository();
      
      final activeSchedules = await scheduleRepo.getByStatus(ScheduleStatus.active);
      final completedSchedules = await scheduleRepo.getByStatus(ScheduleStatus.completed);
      
      // Load medicine info for each schedule
      _activeSchedules = await _loadSchedulesWithMedicine(activeSchedules, medicineRepo);
      _completedSchedules = await _loadSchedulesWithMedicine(completedSchedules, medicineRepo);
    } catch (e) {
      debugPrint('Error loading schedules: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<List<_ScheduleWithMedicine>> _loadSchedulesWithMedicine(
    List<MedicationSchedule> schedules,
    MedicineRepository medicineRepo,
  ) async {
    final result = <_ScheduleWithMedicine>[];
    for (final schedule in schedules) {
      final medicine = await medicineRepo.getMedicineById(schedule.medicineId);
      if (medicine != null) {
        result.add(_ScheduleWithMedicine(schedule: schedule, medicine: medicine));
      }
    }
    return result;
  }

  Future<void> _markAsCompleted(MedicationSchedule schedule) async {
    try {
      final scheduleRepo = ScheduleRepository();
      await scheduleRepo.updateStatus(schedule.id, ScheduleStatus.completed);
      _loadData();
    } catch (e) {
      debugPrint('Error marking as completed: $e');
    }
  }

  Future<void> _deleteSchedule(MedicationSchedule schedule) async {
    final copy = AppLocalizations.of(context)!;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(copy.scheduleDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(copy.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(copy.commonDelete),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        final scheduleRepo = ScheduleRepository();
        await scheduleRepo.delete(schedule.id);
        _loadData();
      } catch (e) {
        debugPrint('Error deleting schedule: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return Scaffold(
      backgroundColor: isDark ? voidBlack : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          copy.scheduleTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: textColor.withValues(alpha: 0.5),
          indicatorColor: theme.colorScheme.primary,
          tabs: [
            Tab(text: copy.scheduleActive(_activeSchedules.length)),
            Tab(text: copy.scheduleCompleted(_completedSchedules.length)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildScheduleList(_activeSchedules, copy, isDark, textColor, isActive: true),
                _buildScheduleList(_completedSchedules, copy, isDark, textColor, isActive: false),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).pushNamed('/schedule/add');
          if (result == true) _loadData();
        },
        icon: const Icon(Icons.add),
        label: Text(copy.scheduleAdd),
      ),
    );
  }

  Widget _buildScheduleList(
    List<_ScheduleWithMedicine> schedules,
    AppLocalizations copy,
    bool isDark,
    Color textColor, {
    required bool isActive,
  }) {
    if (schedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule_outlined,
              size: 64,
              color: textColor.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              copy.scheduleEmpty,
              style: TextStyle(color: textColor.withValues(alpha: 0.5)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: schedules.length,
        itemBuilder: (context, index) {
          final item = schedules[index];
          return _ScheduleCard(
            schedule: item.schedule,
            medicine: item.medicine,
            isActive: isActive,
            onComplete: () => _markAsCompleted(item.schedule),
            onDelete: () => _deleteSchedule(item.schedule),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _ScheduleWithMedicine {
  final MedicationSchedule schedule;
  final Medicine medicine;

  _ScheduleWithMedicine({required this.schedule, required this.medicine});
}

class _ScheduleCard extends StatelessWidget {
  final MedicationSchedule schedule;
  final Medicine medicine;
  final bool isActive;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const _ScheduleCard({
    required this.schedule,
    required this.medicine,
    required this.isActive,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.medication_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${schedule.dosage.toStringAsFixed(0)} ${schedule.dosageUnit} · ${copy.scheduleTimesDay(schedule.timesPerDay)}',
                      style: TextStyle(
                        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'complete') onComplete();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'complete',
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 20),
                          const SizedBox(width: 8),
                          Text(copy.scheduleMarkComplete),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(copy.commonDelete, style: const TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Times
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: schedule.reminderTimesList.map((time) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.alarm, size: 16, color: theme.colorScheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          
          // Progress (if has end date)
          if (schedule.totalDays != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (schedule.currentDay / schedule.totalDays!).clamp(0.0, 1.0),
                      backgroundColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  copy.scheduleDayProgress(schedule.currentDay, schedule.totalDays!),
                  style: TextStyle(
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
