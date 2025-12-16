import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Edit Medicine Screen - Edit inventory item details
class EditMedicineScreen extends StatefulWidget {
  const EditMedicineScreen({
    super.key,
    required this.inventoryId,
  });

  final int inventoryId;
  static const routeName = '/medicine/edit';

  @override
  State<EditMedicineScreen> createState() => _EditMedicineScreenState();
}

class _EditMedicineScreenState extends State<EditMedicineScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _notFound = false;

  // Medicine info (readonly)
  String _medicineName = '';
  String _brandName = '';
  String _strength = '';
  String _form = '';

  // Editable inventory data
  double _quantity = 0;
  String _unit = 'pills';
  DateTime? _expiryDate;
  String _locationNote = '';

  InventoryItem? _inventory;
  Medicine? _medicine;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final inventoryRepo = InventoryRepository();
      final medicineRepo = MedicineRepository();

      final inventory = await inventoryRepo.getById(widget.inventoryId);
      if (inventory == null) {
        setState(() {
          _isLoading = false;
          _notFound = true;
        });
        return;
      }

      final medicine = await medicineRepo.getById(inventory.medicineId);

      setState(() {
        _inventory = inventory;
        _medicine = medicine;
        _medicineName = medicine?.name ?? 'Unknown';
        _brandName = medicine?.brandName ?? '';
        _strength = medicine?.strength ?? '';
        _form = medicine?.form ?? '';
        _quantity = inventory.quantity;
        _unit = inventory.unit;
        _expiryDate = inventory.expiryDate;
        _locationNote = inventory.locationNote ?? '';
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading inventory: $e');
      setState(() {
        _isLoading = false;
        _notFound = true;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final inventoryRepo = InventoryRepository();

      await inventoryRepo.update(
        _inventory!.copyWith(
          quantity: _quantity,
          unit: _unit,
          expiryDate: _expiryDate,
          locationNote: _locationNote.isEmpty ? null : _locationNote,
        ),
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Error saving: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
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
        content: Text(copy.editDeleteMessage(_medicineName)),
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
        final inventoryRepo = InventoryRepository();
        await inventoryRepo.delete(widget.inventoryId);
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        debugPrint('Error deleting: $e');
      }
    }
  }

  Future<void> _pickExpiryDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (date != null) {
      setState(() => _expiryDate = date);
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
        child: Text(
          copy.editNotFound,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Medicine info (readonly)
          _buildMedicineInfoCard(copy, isDark, textColor),
          const SizedBox(height: 24),

          // Quantity
          _buildTextField(
            label: copy.editQuantity,
            value: _quantity.toStringAsFixed(0),
            onChanged: (v) => setState(() => _quantity = double.tryParse(v) ?? 0),
            keyboardType: TextInputType.number,
            suffix: _unit,
          ),
          const SizedBox(height: 16),

          // Expiry Date
          _buildDateField(
            label: copy.editExpiry,
            value: _expiryDate,
            onTap: _pickExpiryDate,
          ),
          const SizedBox(height: 16),

          // Location Note
          _buildTextField(
            label: copy.editLocation,
            value: _locationNote,
            onChanged: (v) => setState(() => _locationNote = v),
            hint: copy.editLocationPlaceholder,
          ),
          const SizedBox(height: 32),

          // Save button
          FilledButton(
            onPressed: _isSaving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedCornerShape(12),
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
        ],
      ),
    );
  }

  Widget _buildMedicineInfoCard(AppLocalizations copy, bool isDark, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.editMedicineName,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _medicineName,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          if (_strength.isNotEmpty || _form.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [_form, _strength].where((s) => s.isNotEmpty).join(' - '),
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    String? hint,
    String? suffix,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffix,
            filled: true,
            fillColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value != null
                      ? '${value.day}/${value.month}/${value.year}'
                      : 'Select date',
                  style: TextStyle(
                    color: value != null
                        ? (isDark ? Colors.white : Colors.black)
                        : (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Helper extension for RoundedCornerShape shorthand
RoundedRectangleBorder RoundedCornerShape(double radius) {
  return RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}
