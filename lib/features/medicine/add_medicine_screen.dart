import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../data/services/drug_suggestion_service.dart';
import '../../data/repositories/parsed_drug_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';

/// Add Medicine Screen - Multi-step form
class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key, this.cabinetId});

  final int? cabinetId;
  static const routeName = '/medicine/add';

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  
  int _currentStep = 0;
  bool _isLoading = false;
  
  // Form data
  String _name = '';
  String? _brandName;
  String _form = 'Tablet';
  String? _strength;
  String _groupId = 'pain_relief';
  bool _isPrescription = false;
  bool _isForChildren = false;
  String? _notes;
  
  // Inventory data
  double _quantity = 10;
  String _unit = 'pills';
  DateTime? _expiryDate;
  String? _locationNote;
  int? _selectedCabinetId;
  int? _ownerMemberId;
  
  // Data
  List<MedicineGroup> _groups = [];
  List<Cabinet> _cabinets = [];
  List<FamilyMember> _members = [];
  final _suggestionService = DrugSuggestionService();
  final _drugRepository = ParsedDrugRepository();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCabinetId = widget.cabinetId;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final drugRef = DrugReferenceService();
      final cabinetRepo = CabinetRepository();
      final memberRepo = FamilyMemberRepository();
      
      final groupsFuture = drugRef.getAllGroups();
      final cabinetsFuture = cabinetRepo.getAll();
      final membersFuture = memberRepo.getAll();

      _groups = await groupsFuture;
      _cabinets = await cabinetsFuture;
      _members = await membersFuture;

      
      if (_selectedCabinetId == null && _cabinets.isNotEmpty) {
        _selectedCabinetId = _cabinets.first.id;
      }
      if (_groups.isNotEmpty) {
        _groupId = _groups.first.id;
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
    }
    setState(() => _isLoading = false);
  }

  void _nextStep() {
    if (_currentStep < 2) {
      if (_currentStep == 0 && !_validateStep0()) return;
      if (_currentStep == 1 && !_validateStep1()) return;
      
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _saveMedicine();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  bool _validateStep0() {
    return _name.trim().isNotEmpty && _form.isNotEmpty;
  }

  bool _validateStep1() {
    return _quantity > 0 && _unit.isNotEmpty && _selectedCabinetId != null;
  }

  Future<void> _saveMedicine() async {
    setState(() => _isLoading = true);
    try {
      final medicineRepo = MedicineRepository();
      
      final medicine = Medicine(
        name: _name.trim(),
        brandName: _brandName?.trim(),
        form: _form,
        strength: _strength?.trim(),
        groupId: _groupId,
        isPrescription: _isPrescription,
        isForChildren: _isForChildren,
        notes: _notes?.trim(),
      );
      
      final inventory = InventoryItem(
        medicineId: 0, // Will be set after insert
        cabinetId: _selectedCabinetId!,
        quantity: _quantity,
        unit: _unit,
        expiryDate: _expiryDate,
        locationNote: _locationNote?.trim(),
      );
      
      await medicineRepo.addMedicineWithInventory(
        medicine: medicine,
        cabinetId: _selectedCabinetId!,
        quantity: _quantity,
        unit: _unit,
        expiryDate: _expiryDate,
        locationNote: _locationNote?.trim(),
        ownerMemberId: _ownerMemberId,
      );
      
      if (mounted) {
        Navigator.of(context).pop(true); // Return success
      }
    } catch (e) {
      debugPrint('Error saving medicine: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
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

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: _previousStep,
        ),
        title: Text(
          copy.addMedicineTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                copy.addStepIndicator(_currentStep + 1),
                style: TextStyle(color: textColor.withOpacity(0.7)),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Progress indicator
                _buildProgressIndicator(),
                
                // Form pages
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStep0BasicInfo(copy, isDark, textColor),
                      _buildStep1InventoryInfo(copy, isDark, textColor),
                      _buildStep2Review(copy, isDark, textColor),
                    ],
                  ),
                ),
                
                // Bottom button
                _buildBottomButton(copy, isDark),
              ],
            ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: List.generate(3, (index) {
          final isCompleted = index < _currentStep;
          final isCurrent = index == _currentStep;
          
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isCompleted || isCurrent
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep0BasicInfo(AppLocalizations copy, bool isDark, Color textColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.addStep1Title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            copy.addStep1Desc,
            style: TextStyle(color: textColor.withOpacity(0.7)),
          ),
          const SizedBox(height: 24),
          
          // Medicine Name with Autocomplete
          _buildAutocompleteField(
            label: copy.addFieldName,
            controller: _nameController,
            onSelected: (v) async {
              setState(() => _name = v);
              final details = await _suggestionService.getDetailsForName(v);
              if (details.isNotEmpty && mounted) {
                // If we found a monograph mapping, try to auto-select group
                if (details['monographId'] != null) {
                   // Logic to find best group...
                }
              }
            },
            onChanged: (v) => setState(() => _name = v),
            required: true,
          ),
          const SizedBox(height: 16),
          
          // Brand Name
          _buildTextField(
            label: copy.addFieldBrand,
            value: _brandName ?? '',
            onChanged: (v) => setState(() => _brandName = v.isEmpty ? null : v),
          ),
          const SizedBox(height: 16),
          
          // Form (Tablet, Syrup, etc.)
          _buildDropdown(
            label: copy.addFieldForm,
            value: _form,
            items: ['Tablet', 'Capsule', 'Syrup', 'Powder', 'Injection', 'Cream', 'Drops'],
            onChanged: (v) => setState(() => _form = v ?? _form),
          ),
          const SizedBox(height: 16),
          
          // Strength
          _buildTextField(
            label: copy.addFieldStrength,
            value: _strength ?? '',
            onChanged: (v) => setState(() => _strength = v.isEmpty ? null : v),
            hint: '500mg, 250ml, etc.',
          ),
          const SizedBox(height: 16),
          
          // Medicine Group
          _buildDropdown(
            label: copy.addFieldGroup,
            value: _groupId,
            items: _groups.map((g) => g.id).toList(),
            itemLabels: _groups.map((g) => g.label).toList(),
            onChanged: (v) => setState(() => _groupId = v ?? _groupId),
          ),
          const SizedBox(height: 16),
          
          // Toggles
          _buildSwitch(
            label: copy.addFieldPrescription,
            value: _isPrescription,
            onChanged: (v) => setState(() => _isPrescription = v),
          ),
          _buildSwitch(
            label: copy.addFieldForChildren,
            value: _isForChildren,
            onChanged: (v) => setState(() => _isForChildren = v),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1InventoryInfo(AppLocalizations copy, bool isDark, Color textColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.addStep2Title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            copy.addStep2Desc,
            style: TextStyle(color: textColor.withOpacity(0.7)),
          ),
          const SizedBox(height: 24),
          
          // Cabinet selection
          _buildDropdown(
            label: copy.addFieldCabinet,
            value: _selectedCabinetId?.toString() ?? '',
            items: _cabinets.map((c) => c.id.toString()).toList(),
            itemLabels: _cabinets.map((c) => c.name).toList(),
            onChanged: (v) => setState(() => _selectedCabinetId = int.tryParse(v ?? '')),
          ),
          const SizedBox(height: 16),

          // Member selection (Owner)
          if (_members.isNotEmpty) ...[
            _buildDropdown(
              label: copy.familyTitle, // Use "Thành viên" or similar
              value: _ownerMemberId?.toString() ?? '',
              items: ['', ..._members.map((m) => m.id.toString())],
              itemLabels: ['Unassigned', ..._members.map((m) => m.name)],
              onChanged: (v) => setState(() => _ownerMemberId = int.tryParse(v ?? '')),
            ),
            const SizedBox(height: 16),
          ],
          
          // Quantity
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildTextField(
                  label: copy.addFieldQuantity,
                  value: _quantity.toStringAsFixed(0),
                  onChanged: (v) => setState(() => _quantity = double.tryParse(v) ?? 0),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: _buildDropdown(
                  label: copy.addFieldUnit,
                  value: _unit,
                  items: ['pills', 'tablets', 'capsules', 'ml', 'packets', 'tubes'],
                  onChanged: (v) => setState(() => _unit = v ?? _unit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Expiry Date
          _buildDateField(
            label: copy.addFieldExpiry,
            value: _expiryDate,
            onTap: _pickExpiryDate,
          ),
          const SizedBox(height: 16),
          
          // Location note
          _buildTextField(
            label: copy.addFieldLocation,
            value: _locationNote ?? '',
            onChanged: (v) => setState(() => _locationNote = v.isEmpty ? null : v),
            hint: copy.addFieldLocationHint,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Review(AppLocalizations copy, bool isDark, Color textColor) {
    final selectedCabinet = _cabinets.firstWhere(
      (c) => c.id == _selectedCabinetId,
      orElse: () => Cabinet(id: 0, name: 'Unknown', isDefault: false, createdAt: DateTime.now()),
    );
    final selectedGroup = _groups.firstWhere(
      (g) => g.id == _groupId,
      orElse: () => const MedicineGroup(id: '', label: 'Unknown', iconKey: 'pill', colorKey: 'blue'),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.addStep3Title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            copy.addStep3Desc,
            style: TextStyle(color: textColor.withOpacity(0.7)),
          ),
          const SizedBox(height: 24),
          
          // Review card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.12),
              ),
            ),
            child: Column(
              children: [
                _buildReviewRow(copy.addFieldName, _name),
                if (_brandName != null) _buildReviewRow(copy.addFieldBrand, _brandName!),
                _buildReviewRow(copy.addFieldForm, _form),
                if (_strength != null) _buildReviewRow(copy.addFieldStrength, _strength!),
                _buildReviewRow(copy.addFieldGroup, selectedGroup.label),
                const Divider(height: 24),
                _buildReviewRow(copy.addFieldCabinet, selectedCabinet.name),
                _buildReviewRow(copy.addFieldQuantity, '$_quantity $_unit'),
                if (_expiryDate != null) 
                  _buildReviewRow(
                    copy.addFieldExpiry, 
                    '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}',
                  ),
                if (_locationNote != null) _buildReviewRow(copy.addFieldLocation, _locationNote!),
                const Divider(height: 24),
                _buildReviewRow(
                  copy.addFieldPrescription, 
                  _isPrescription ? '✓' : '✗',
                ),
                _buildReviewRow(
                  copy.addFieldForChildren, 
                  _isForChildren ? '✓' : '✗',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.6),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(AppLocalizations copy, bool isDark) {
    final isLastStep = _currentStep == 2;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: FilledButton(
        onPressed: _isLoading ? null : _nextStep,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(
                isLastStep ? copy.addButtonSave : copy.commonNext,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    bool required = false,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          required ? '$label *' : label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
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

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    List<String>? itemLabels,
    required ValueChanged<String?> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labels = itemLabels ?? items;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : (items.isNotEmpty ? items.first : null),
              isExpanded: true,
              items: List.generate(items.length, (i) {
                return DropdownMenuItem(
                  value: items[i],
                  child: Text(labels[i]),
                );
              }),
              onChanged: onChanged,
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
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.8),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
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
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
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
                        : (isDark ? Colors.white : Colors.black).withOpacity(0.5),
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: (isDark ? Colors.white : Colors.black).withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAutocompleteField({
    required String label,
    required TextEditingController controller,
    required ValueSelected<String> onSelected,
    required ValueChanged<String> onChanged,
    bool required = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          required ? '$label *' : label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 8),
        Autocomplete<String>(
          optionsBuilder: (textEditingValue) async {
            if (textEditingValue.text == '') return const Iterable<String>.empty();
            
            // Get suggestions from both sources concurrently
            final results = await Future.wait([
              _suggestionService.getSuggestions(textEditingValue.text),
              _drugRepository.findSimilarDrugs(
                textEditingValue.text,
                threshold: 0.6,
                limit: 5,
              ),
            ]);
            
            final staticSuggestions = results[0] as List<String>;
            final learnedDrugs = results[1] as List;
            final learnedNames = learnedDrugs.map((m) => m.name).toSet();
            
            // Merge and deduplicate (prioritize learned drugs)
            final allSuggestions = <String>[
              ...learnedNames,
              ...staticSuggestions.where((s) => !learnedNames.contains(s)),
            ];
            
            return allSuggestions.take(10);
          },
          onSelected: onSelected,
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              decoration: InputDecoration(
                filled: true,
                fillColor: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                child: SizedBox(
                   width: MediaQuery.of(context).size.width - 48,
                   height: 200,
                   child: ListView.builder(
                     padding: EdgeInsets.zero,
                     itemCount: options.length,
                     itemBuilder: (context, index) {
                       final option = options.elementAt(index);
                       return ListTile(
                         title: Text(option),
                         onTap: () => onSelected(option),
                       );
                     },
                   ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}

typedef ValueSelected<T> = void Function(T value);
