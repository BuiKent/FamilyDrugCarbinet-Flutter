import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../home/home_state.dart';

class CabinetReviewScreen extends StatefulWidget {
  final List<DetectedMedicine> medicines;
  final Map<String, DrugMonograph?> monographs;
  final VisionMode mode;

  const CabinetReviewScreen({
    super.key,
    required this.medicines,
    required this.monographs,
    required this.mode,
  });

  @override
  State<CabinetReviewScreen> createState() => _CabinetReviewScreenState();
}

class _CabinetReviewScreenState extends State<CabinetReviewScreen> {
  final DrugReferenceService _drugService = DrugReferenceService();
  List<MedicineGroup> _allGroups = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    final groups = await _drugService.getAllGroups();
    setState(() {
      _allGroups = groups;
      _isLoading = false;
      
      // Initialize groupIds for medicines based on monographs if not already set
      for (var med in widget.medicines) {
        if (med.groupId == null) {
          final monograph = widget.monographs[med.text];
          med.groupId = _mapToGroupId(monograph?.therapeuticClass);
        }
      }
    });
  }

  String? _mapToGroupId(String? therapeuticClass) {
    if (therapeuticClass == null) return null; // No fallback - let user choose
    
    final normalized = therapeuticClass.toLowerCase();
    if (normalized.contains('hạ sốt') || normalized.contains('giảm đau') || normalized.contains('pain') || normalized.contains('fever')) {
      return 'pain_fever';
    } else if (normalized.contains('tiêu hóa') || normalized.contains('dạ dày') || normalized.contains('digestive') || normalized.contains('stomach')) {
      return 'digestive';
    } else if (normalized.contains('dị ứng') || normalized.contains('allergy') || normalized.contains('histamin')) {
      return 'allergy';
    } else if (normalized.contains('hô hấp') || normalized.contains('ho') || normalized.contains('respiratory') || normalized.contains('cough')) {
      return 'respiratory';
    } else if (normalized.contains('kháng sinh') || normalized.contains('antibiotic')) {
      return 'antibiotic';
    } else if (normalized.contains('huyết áp') || normalized.contains('blood pressure') || normalized.contains('tim mạch')) {
      return 'blood_pressure';
    } else if (normalized.contains('vitamin') || normalized.contains('khoáng chất') || normalized.contains('supplement')) {
      return 'vitamins';
    } else if (normalized.contains('ngoài da') || normalized.contains('da liễu') || normalized.contains('skin')) {
      return 'dermatology';
    } else if (normalized.contains('đái tháo đường') || normalized.contains('diabetes')) {
      return 'diabetes';
    } else if (normalized.contains('trẻ em') || normalized.contains('kids')) {
      return 'kids';
    } else if (normalized.contains('cấp cứu') || normalized.contains('emergency')) {
      return 'emergency';
    }
    
    return null; // Unknown category - let user choose
  }

  Future<void> _saveAll() async {
    setState(() => _isSaving = true);
    
    final cabinetRepo = CabinetRepository();
    final selected = widget.medicines.where((m) => m.isSelected).toList();
    
    try {
      final defaultCabinet = await cabinetRepo.getDefault();
      int savedCount = 0;

      await (await AppDatabase.instance.database).transaction((txn) async {
        for (final med in selected) {
          final monograph = widget.monographs[med.text];
          final medicineMap = {
            'name': med.text,
            'brandName': null,
            'form': 'Unknown',
            'strength': med.strength,
            'groupId': med.groupId ?? 'pain_fever', // Fallback only when saving
            'monographId': monograph?.id,
            'isPrescription': widget.mode == VisionMode.prescription ? 1 : 0,
            'isForChildren': 0,
            'notes': 'Added via Smart Scan (${widget.mode.name})${med.company != null ? " - Co: ${med.company}" : ""}${med.groupId == null ? " - User selected group" : ""}',
          };
          
          final medicineId = await txn.insert('medicines', medicineMap);
          
          if (defaultCabinet != null && medicineId > 0) {
            final inventoryMap = {
              'medicineId': medicineId,
              'cabinetId': defaultCabinet.id,
              'quantity': 1.0,
              'unit': 'box',
              'expiryDate': DateTime.now().add(const Duration(days: 365)).toIso8601String(),
              'locationNote': 'Scanned cabinet item',
            };
            await txn.insert('inventory_items', inventoryMap);
          }
          savedCount++;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã thêm $savedCount thuốc vào tủ.')),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      debugPrint('❌ [CabinetReviewScreen] Save error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi lưu thuốc: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: AppColors.background(Theme.of(context).brightness == Brightness.dark),
      appBar: AppBar(
        title: Text('Xác nhận thuốc quét được'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.medicines.length,
                    itemBuilder: (context, index) {
                      final med = widget.medicines[index];
                      return _buildMedicineReviewCard(med);
                    },
                  ),
                ),
                _buildBottomBar(),
              ],
            ),
    );
  }

  Widget _buildMedicineReviewCard(DetectedMedicine med) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monograph = widget.monographs[med.text];
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? Colors.grey[900] : Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: med.isSelected,
                  onChanged: (val) {
                    setState(() => med.isSelected = val ?? false);
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.text,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (med.strength != null)
                        Text(
                          'Hàm lượng: ${med.strength}',
                          style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600], fontSize: 14),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.category_outlined, size: 18),
                const SizedBox(width: 8),
                const Text('Nhóm: ', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    value: med.groupId,
                    underline: const SizedBox(),
                    hint: const Text('⚠️ Chọn nhóm thuốc', style: TextStyle(color: Colors.orange)),
                    items: [
                      // Placeholder for null
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('⚠️ Chọn nhóm thuốc', style: TextStyle(color: Colors.orange)),
                      ),
                      ..._allGroups.map((group) {
                        return DropdownMenuItem<String?>(
                          value: group.id,
                          child: Text(
                            _getLocalizedGroupLabel(group),
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() => med.groupId = val);
                    },
                  ),
                ),
              ],
            ),
            if (monograph != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Phân nhóm tự động: ${monograph.therapeuticClass}',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getLocalizedGroupLabel(MedicineGroup group) {
    // This is a simple fallback, in a real app we'd use localizations
    return group.label;
  }

  Widget _buildBottomBar() {
    final selectedCount = widget.medicines.where((m) => m.isSelected).length;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[900]?.withOpacity(0.8) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Hủy bỏ'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: selectedCount > 0 && !_isSaving ? _saveAll : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text('Thêm $selectedCount thuốc'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
