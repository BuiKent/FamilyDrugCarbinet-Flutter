import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';

/// Add Family Member Screen - Form to add family member profile
class AddFamilyMemberScreen extends StatefulWidget {
  const AddFamilyMemberScreen({super.key, this.memberToEdit});

  final FamilyMember? memberToEdit;
  static const routeName = '/family/add';

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _yearOfBirthController = TextEditingController();
  final _weightController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _conditionsController = TextEditingController();
  final _notesController = TextEditingController();
  
  bool _hasLiverIssue = false;
  bool _hasKidneyIssue = false;
  bool _isPregnant = false;
  bool _isBreastfeeding = false;
  bool _isChild = false;
  bool _isElderly = false;
  bool _isSaving = false;
  
  bool get _isEditing => widget.memberToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final m = widget.memberToEdit!;
      _nameController.text = m.name;
      _yearOfBirthController.text = m.yearOfBirth?.toString() ?? '';
      _weightController.text = m.weightKg?.toString() ?? '';
      _allergiesController.text = m.allergies ?? '';
      _conditionsController.text = m.chronicConditions ?? '';
      _notesController.text = m.notes ?? '';
      _hasLiverIssue = m.hasLiverIssue;
      _hasKidneyIssue = m.hasKidneyIssue;
      _isPregnant = m.isPregnant;
      _isBreastfeeding = m.isBreastfeeding;
      _isChild = m.isChild;
      _isElderly = m.isElderly;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _yearOfBirthController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    _conditionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    try {
      final repo = FamilyMemberRepository();
      final yearOfBirth = int.tryParse(_yearOfBirthController.text.trim());
      final weight = double.tryParse(_weightController.text.trim());
      
      final member = FamilyMember(
        id: widget.memberToEdit?.id ?? 0,
        name: _nameController.text.trim(),
        yearOfBirth: yearOfBirth,
        weightKg: weight,
        hasLiverIssue: _hasLiverIssue,
        hasKidneyIssue: _hasKidneyIssue,
        isPregnant: _isPregnant,
        isBreastfeeding: _isBreastfeeding,
        isChild: _isChild,
        isElderly: _isElderly,
        allergies: _allergiesController.text.trim().isEmpty 
            ? null 
            : _allergiesController.text.trim(),
        chronicConditions: _conditionsController.text.trim().isEmpty 
            ? null 
            : _conditionsController.text.trim(),
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
      );

      if (_isEditing) {
        await repo.update(member);
      } else {
        await repo.insert(member);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Error saving member: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _isSaving = false);
  }

  Future<void> _delete() async {
    final copy = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning, color: Colors.red, size: 48),
        title: Text(copy.familyDeleteTitle),
        content: Text(copy.familyDeleteMessage(_nameController.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(copy.familyDeleteConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.memberToEdit != null) {
      try {
        final repo = FamilyMemberRepository();
        await repo.delete(widget.memberToEdit!.id);
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        debugPrint('Error deleting member: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? copy.familyEditTitle : copy.familyAddTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar placeholder
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                      child: Text(
                        _nameController.text.isNotEmpty 
                            ? _nameController.text[0].toUpperCase() 
                            : '?',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Name
              _buildTextInput(
                label: copy.familyName,
                controller: _nameController,
                required: true,
                icon: Icons.person,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Year of Birth
              _buildTextInput(
                label: copy.familyYearOfBirth,
                controller: _yearOfBirthController,
                icon: Icons.cake,
                keyboardType: TextInputType.number,
                hint: 'VD: 1990',
                onChanged: (val) {
                  final year = int.tryParse(val);
                  if (year != null) {
                    final age = DateTime.now().year - year;
                    setState(() {
                      _isChild = age < 12;
                      _isElderly = age >= 65;
                      if (_isChild || _isElderly) {
                        _isPregnant = false;
                        _isBreastfeeding = false;
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Weight
              _buildTextInput(
                label: copy.familyWeight,
                controller: _weightController,
                icon: Icons.monitor_weight,
                keyboardType: TextInputType.number,
                hint: 'VD: 65',
              ),
              const SizedBox(height: 16),

              // Health Flags
              _buildCheckboxTile(
                title: copy.familyLiverIssue,
                subtitle: copy.familyLiverIssueHint,
                value: _hasLiverIssue,
                onChanged: (v) => setState(() => _hasLiverIssue = v!),
                icon: Icons.warning,
              ),
              _buildCheckboxTile(
                title: copy.familyKidneyIssue,
                subtitle: copy.familyKidneyIssueHint,
                value: _hasKidneyIssue,
                onChanged: (v) => setState(() => _hasKidneyIssue = v!),
                icon: Icons.warning,
              ),
              _buildCheckboxTile(
                title: copy.familyPregnant,
                subtitle: copy.familyPregnantHint,
                value: _isPregnant,
                onChanged: (v) => setState(() => _isPregnant = v!),
                icon: Icons.pregnant_woman,
              ),
              _buildCheckboxTile(
                title: copy.familyBreastfeeding,
                subtitle: copy.familyBreastfeedingHint,
                value: _isBreastfeeding,
                onChanged: (v) => setState(() => _isBreastfeeding = v!),
                icon: Icons.child_friendly,
              ),
              const SizedBox(height: 16),

              // Health info section
              Text(
                copy.familyHealthInfo,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),

              // Allergies
              _buildTextInput(
                label: copy.familyAllergies,
                controller: _allergiesController,
                icon: Icons.warning_amber,
                hint: copy.familyAllergiesHint,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Chronic conditions
              _buildTextInput(
                label: copy.familyConditions,
                controller: _conditionsController,
                icon: Icons.medical_information,
                hint: copy.familyConditionsHint,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Notes
              _buildTextInput(
                label: copy.familyNotes,
                controller: _notesController,
                icon: Icons.notes,
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Save button
              FilledButton(
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_isEditing ? Icons.save : Icons.person_add),
                          const SizedBox(width: 8),
                          Text(_isEditing ? copy.familySave : copy.familyAddButton),
                        ],
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    String? hint,
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label + (required ? ' *' : ''),
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
          ),
        ),
      ),
      validator: required 
          ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
          : null,
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    Map<String, String>? itemLabels,
    required ValueChanged<String?> onChanged,
    IconData? icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return DropdownButtonFormField<String>(
      value: items.contains(value) ? value : items.first,
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(itemLabels?[item] ?? item),
      )).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildCheckboxTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
    IconData? icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: CheckboxListTile(
        title: Text(title),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        onChanged: onChanged,
        secondary: icon != null ? Icon(icon) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
