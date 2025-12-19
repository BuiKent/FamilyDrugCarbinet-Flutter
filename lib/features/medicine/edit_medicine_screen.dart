import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Edit Medicine Screen - Edit medicine details
class EditMedicineScreen extends StatefulWidget {
  const EditMedicineScreen({
    super.key,
    required this.medicineId,
  });

  final int medicineId;
  static const routeName = '/medicine/edit';

  @override
  State<EditMedicineScreen> createState() => _EditMedicineScreenState();
}

class _EditMedicineScreenState extends State<EditMedicineScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _notFound = false;

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _strengthController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedForm = 'Viên nén';
  String _selectedGroupId = 'general';
  bool _isPrescription = false;
  bool _isForChildren = false;
  
  Medicine? _medicine;
  List<MedicineGroup> _groups = [];

  static const _medicineFormOptions = [
    'Viên nén',
    'Viên nang',
    'Siro',
    'Thuốc bột',
    'Thuốc mỡ',
    'Thuốc nhỏ mắt',
    'Thuốc xịt',
    'Thuốc tiêm',
    'Gel',
    'Khác',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _strengthController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final medicineRepo = MedicineRepository();
      final drugRef = DrugReferenceService();
      
      // Load medicine
      final medicine = await medicineRepo.getMedicineById(widget.medicineId);
      if (medicine == null) {
        setState(() {
          _isLoading = false;
          _notFound = true;
        });
        return;
      }
      
      // Load groups
      final groups = await drugRef.getAllGroups();

      setState(() {
        _medicine = medicine;
        _groups = groups;
        
        // Populate form
        _nameController.text = medicine.name;
        _brandController.text = medicine.brandName ?? '';
        _strengthController.text = medicine.strength ?? '';
        _notesController.text = medicine.notes ?? '';
        _selectedForm = medicine.form;
        _selectedGroupId = medicine.groupId;
        _isPrescription = medicine.isPrescription;
        _isForChildren = medicine.isForChildren;
        
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading medicine: $e');
      setState(() {
        _isLoading = false;
        _notFound = true;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    try {
      final medicineRepo = MedicineRepository();
      
      if (_medicine != null) {
        await medicineRepo.updateMedicine(
          _medicine!.copyWith(
            name: _nameController.text.trim(),
            brandName: _brandController.text.trim().isEmpty 
                ? null 
                : _brandController.text.trim(),
            form: _selectedForm,
            strength: _strengthController.text.trim().isEmpty 
                ? null 
                : _strengthController.text.trim(),
            groupId: _selectedGroupId,
            isPrescription: _isPrescription,
            isForChildren: _isForChildren,
            notes: _notesController.text.trim().isEmpty 
                ? null 
                : _notesController.text.trim(),
          ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.editSaveSuccess),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Error saving: $e');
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
        title: Text(copy.editDeleteTitle),
        content: Text(copy.editDeleteMessage(_nameController.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(copy.editDeleteConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final medicineRepo = MedicineRepository();
        await medicineRepo.deleteMedicine(widget.medicineId);
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        debugPrint('Error deleting: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return Scaffold(
      backgroundColor: isDark ? voidBlack : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          copy.editTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _delete,
            tooltip: copy.editDelete,
          ),
        ],
      ),
      body: _buildBody(copy, isDark, textColor),
    );
  }

  Widget _buildBody(AppLocalizations copy, bool isDark, Color textColor) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_notFound) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              copy.editNotFound,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name
            _buildTextInput(
              label: copy.editName,
              controller: _nameController,
              required: true,
              icon: Icons.medication,
            ),
            const SizedBox(height: 16),

            // Brand Name
            _buildTextInput(
              label: copy.editBrand,
              controller: _brandController,
              icon: Icons.business,
            ),
            const SizedBox(height: 16),

            // Strength
            _buildTextInput(
              label: copy.editStrength,
              controller: _strengthController,
              hint: 'VD: 500mg, 10ml',
              icon: Icons.scale,
            ),
            const SizedBox(height: 16),

            // Form dropdown
            _buildDropdown(
              label: copy.editForm,
              value: _selectedForm,
              items: _medicineFormOptions,
              onChanged: (v) => setState(() => _selectedForm = v!),
              icon: Icons.category,
            ),
            const SizedBox(height: 16),

            // Group dropdown
            if (_groups.isNotEmpty)
              _buildDropdown(
                label: copy.editGroup,
                value: _selectedGroupId,
                items: _groups.map((g) => g.id).toList(),
                itemLabels: {for (var g in _groups) g.id: g.label},
                onChanged: (v) => setState(() => _selectedGroupId = v!),
                icon: Icons.folder,
              ),
            const SizedBox(height: 16),

            // Checkboxes
            _buildCheckboxTile(
              title: copy.editPrescription,
              subtitle: copy.editPrescriptionHint,
              value: _isPrescription,
              onChanged: (v) => setState(() => _isPrescription = v!),
              icon: Icons.receipt_long,
            ),
            _buildCheckboxTile(
              title: copy.editForChildren,
              subtitle: copy.editForChildrenHint,
              value: _isForChildren,
              onChanged: (v) => setState(() => _isForChildren = v!),
              icon: Icons.child_care,
            ),
            const SizedBox(height: 16),

            // Notes
            _buildTextInput(
              label: copy.editNotes,
              controller: _notesController,
              maxLines: 3,
              icon: Icons.notes,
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
                        const Icon(Icons.save),
                        const SizedBox(width: 8),
                        Text(copy.editSave),
                      ],
                    ),
            ),
            const SizedBox(height: 32),
          ],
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
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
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
