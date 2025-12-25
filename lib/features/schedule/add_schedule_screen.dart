import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../theme/app_colors.dart';

/// Add Schedule Screen - Create medication reminder
class AddScheduleScreen extends StatefulWidget {
  const AddScheduleScreen({super.key, this.medicineId});

  final int? medicineId;
  static const routeName = '/schedule/add';

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  bool _isLoading = false;
  bool _isLoadingData = true;
  
  // Data lists
  List<MedicineWithInventory> _medicines = [];
  List<FamilyMember> _members = [];
  
  // Form fields
  int? _selectedMedicineId;
  int? _selectedMemberId; // null = family
  double _dosage = 1;
  String _dosageUnit = 'pills';
  int _timesPerDay = 2;
  List<TimeOfDay> _reminderTimes = [
    const TimeOfDay(hour: 8, minute: 0),
    const TimeOfDay(hour: 20, minute: 0),
  ];
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _subtractFromInventory = true;
  String? _notes;

  @override
  void initState() {
    super.initState();
    _selectedMedicineId = widget.medicineId;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoadingData = true);
    try {
      final medicineRepo = MedicineRepository();
      final memberRepo = FamilyMemberRepository();
      final cabinetRepo = CabinetRepository();
      
      // Load all medicines from all cabinets
      final cabinets = await cabinetRepo.getAll();
      _medicines = [];
      for (final cabinet in cabinets) {
        final meds = await medicineRepo.getMedicinesWithInventory(cabinet.id);
        _medicines.addAll(meds);
      }
      
      _members = await memberRepo.getAll();
      
      if (_selectedMedicineId == null && _medicines.isNotEmpty) {
        _selectedMedicineId = _medicines.first.medicine.id;
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
    }
    setState(() => _isLoadingData = false);
  }

  void _updateTimesPerDay(int times) {
    setState(() {
      _timesPerDay = times;
      // Generate default times based on times per day
      _reminderTimes = List.generate(times, (i) {
        final hour = 8 + (12 * i / times).round();
        return TimeOfDay(hour: hour.clamp(6, 22), minute: 0);
      });
    });
  }

  Future<void> _pickTime(int index) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTimes[index],
    );
    if (time != null) {
      setState(() {
        _reminderTimes[index] = time;
      });
    }
  }

  Future<void> _pickStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _startDate = date);
    }
  }

  Future<void> _pickEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate.add(const Duration(days: 7)),
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _endDate = date);
    }
  }

  Future<void> _saveSchedule() async {
    if (_selectedMedicineId == null) return;
    
    setState(() => _isLoading = true);
    try {
      final scheduleRepo = ScheduleRepository();
      
      // Convert times to JSON array string
      final timesJson = '[${_reminderTimes.map((t) => '"${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}"').join(',')}]';
      
      final schedule = MedicationSchedule(
        medicineId: _selectedMedicineId!,
        memberId: _selectedMemberId,
        dosage: _dosage,
        dosageUnit: _dosageUnit,
        timesPerDay: _timesPerDay,
        reminderTimes: timesJson,
        startDate: _startDate,
        endDate: _endDate,
        notes: _notes?.trim(),
        createdAt: DateTime.now(),
        subtractFromInventory: _subtractFromInventory,
      );
      
      await scheduleRepo.insert(schedule);
      
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Error saving schedule: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          copy.addScheduleTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Medicine selector
                  _buildSectionTitle(copy.addScheduleMedicine, textColor),
                  const SizedBox(height: 8),
                  _buildMedicineSelector(isDark),
                  const SizedBox(height: 24),
                  
                  // Member selector
                  _buildSectionTitle(copy.addScheduleFor, textColor),
                  const SizedBox(height: 8),
                  _buildMemberSelector(copy, isDark),
                  const SizedBox(height: 24),
                  
                  // Dosage
                  _buildSectionTitle(copy.addScheduleDosage, textColor),
                  const SizedBox(height: 8),
                  _buildDosageSelector(isDark),
                  const SizedBox(height: 24),
                  
                  // Times per day
                  _buildSectionTitle(copy.addScheduleFrequency, textColor),
                  const SizedBox(height: 8),
                  _buildFrequencySelector(isDark),
                  const SizedBox(height: 24),
                  
                  // Reminder times
                  _buildSectionTitle(copy.addScheduleTimes, textColor),
                  const SizedBox(height: 8),
                  _buildTimesPicker(isDark, copy),
                  const SizedBox(height: 24),
                  
                  // Duration
                  _buildSectionTitle(copy.addScheduleDuration, textColor),
                  const SizedBox(height: 8),
                  _buildDurationSelector(copy, isDark),
                  const SizedBox(height: 24),
                  
                  // Options
                  _buildSwitch(
                    label: copy.addScheduleSubtract,
                    value: _subtractFromInventory,
                    onChanged: (v) => setState(() => _subtractFromInventory = v),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 100), // Space for FAB
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_schedule_fab',
        onPressed: _isLoading ? null : _saveSchedule,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.check),
        label: Text(copy.addScheduleSave),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: textColor,
      ),
    );
  }

  Widget _buildMedicineSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedMedicineId,
          isExpanded: true,
          hint: const Text('Select medicine'),
          items: _medicines.map((m) {
            return DropdownMenuItem(
              value: m.medicine.id,
              child: Text('${m.medicine.name} (${m.quantity.toStringAsFixed(0)} ${m.unit})'),
            );
          }).toList(),
          onChanged: (v) => setState(() => _selectedMedicineId = v),
        ),
      ),
    );
  }

  Widget _buildMemberSelector(AppLocalizations copy, bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(copy.addScheduleFamilyAll),
          selected: _selectedMemberId == null,
          onSelected: (selected) {
            if (selected) setState(() => _selectedMemberId = null);
          },
        ),
        ..._members.map((member) {
          return ChoiceChip(
            label: Text(member.name),
            selected: _selectedMemberId == member.id,
            onSelected: (selected) {
              if (selected) setState(() => _selectedMemberId = member.id);
            },
          );
        }),
      ],
    );
  }

  Widget _buildDosageSelector(bool isDark) {
    return Row(
      children: [
        // Quantity selector
        Container(
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: _dosage > 0.5 ? () => setState(() => _dosage -= 0.5) : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _dosage % 1 == 0 ? _dosage.toStringAsFixed(0) : _dosage.toString(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _dosage += 0.5),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Unit selector
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _dosageUnit,
                isExpanded: true,
                items: ['pills', 'tablets', 'capsules', 'ml', 'drops'].map((u) {
                  return DropdownMenuItem(value: u, child: Text(u));
                }).toList(),
                onChanged: (v) => setState(() => _dosageUnit = v ?? _dosageUnit),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrequencySelector(bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [1, 2, 3, 4].map((times) {
        return ChoiceChip(
          label: Text('$times time${times > 1 ? 's' : ''}/day'),
          selected: _timesPerDay == times,
          onSelected: (selected) {
            if (selected) _updateTimesPerDay(times);
          },
        );
      }).toList(),
    );
  }

  Widget _buildTimesPicker(bool isDark, AppLocalizations copy) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(_timesPerDay, (i) {
        final time = i < _reminderTimes.length 
            ? _reminderTimes[i] 
            : const TimeOfDay(hour: 12, minute: 0);
        
        return ActionChip(
          avatar: const Icon(Icons.access_time, size: 18),
          label: Text(
            '${copy.addScheduleTimeN(i + 1)}: ${time.format(context)}',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          onPressed: () => _pickTime(i),
        );
      }),
    );
  }

  Widget _buildDurationSelector(AppLocalizations copy, bool isDark) {
    return Column(
      children: [
        // Start date
        InkWell(
          onTap: _pickStartDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(copy.addScheduleStart, style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6), fontSize: 12)),
                      Text('${_startDate.day}/${_startDate.month}/${_startDate.year}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // End date (optional)
        InkWell(
          onTap: _pickEndDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(copy.addScheduleEnd, style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6), fontSize: 12)),
                      Text(
                        _endDate != null 
                            ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                            : copy.addScheduleOngoing,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                if (_endDate != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => setState(() => _endDate = null),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitch({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
