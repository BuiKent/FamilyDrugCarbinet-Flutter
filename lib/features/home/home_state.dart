import 'package:flutter/material.dart';
import '../../data/data.dart';

/// Filter options for medicine groups
enum GroupFilter {
  all,
  expiringSoon,
  adults,
  children,
  otc,
  prescription,
}

/// UI model for medicine group display
class MedicineGroupUi {
  final String id;
  final String label;
  final String iconKey;
  final String colorKey;
  final int medicineCount;
  final int expiringCount;
  final int expiredCount;

  const MedicineGroupUi({
    required this.id,
    required this.label,
    this.iconKey = 'pill',
    this.colorKey = 'blue',
    this.medicineCount = 0,
    this.expiringCount = 0,
    this.expiredCount = 0,
  });

  bool get hasAlerts => expiringCount > 0 || expiredCount > 0;
}

/// Home screen state
class HomeState extends ChangeNotifier {
  final MedicineRepository _medicineRepo;
  final CabinetRepository _cabinetRepo;
  final DrugReferenceService _drugRefService;

  bool _isLoading = true;
  List<Cabinet> _cabinets = [];
  int? _selectedCabinetId;
  GroupFilter _selectedFilter = GroupFilter.all;
  List<MedicineGroupUi> _groups = [];
  List<MedicineGroupUi> _filteredGroups = [];
  List<MedicineWithInventory> _allMedicines = [];
  
  // Alert states
  int _totalMedicines = 0;
  int _expiringCount = 0;
  int _expiredCount = 0;
  bool _isDisposed = false;

  HomeState({
    MedicineRepository? medicineRepo,
    CabinetRepository? cabinetRepo,
    DrugReferenceService? drugRefService,
  })  : _medicineRepo = medicineRepo ?? MedicineRepository(),
        _cabinetRepo = cabinetRepo ?? CabinetRepository(),
        _drugRefService = drugRefService ?? DrugReferenceService() {
    _init();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  // Getters
  bool get isLoading => _isLoading;
  List<Cabinet> get cabinets => _cabinets;
  int? get selectedCabinetId => _selectedCabinetId;
  GroupFilter get selectedFilter => _selectedFilter;
  List<MedicineGroupUi> get groups => _groups;
  List<MedicineGroupUi> get filteredGroups => _filteredGroups;
  int get totalMedicines => _totalMedicines;
  int get expiringCount => _expiringCount;
  int get expiredCount => _expiredCount;
  bool get hasAlerts => _expiringCount > 0 || _expiredCount > 0;

  Future<void> _init() async {
    try {
      // Seeding moved to main.dart for better performance
      await loadData();
    } catch (e) {
      debugPrint('Critical error in HomeState init: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadData() async {
    // Only show full loading indicator on first load if no data exists
    if (_cabinets.isEmpty && _allMedicines.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      // Load cabinets
      _cabinets = await _cabinetRepo.getAll();
      
      // Get default cabinet if none selected
      if (_cabinets.isNotEmpty && _selectedCabinetId == null) {
        final defaultCabinet = await _cabinetRepo.getDefault();
        _selectedCabinetId = defaultCabinet?.id ?? _cabinets.first.id;
      }

      // Load medicine groups
      final medicineGroups = await _drugRefService.getAllGroups();
      
      // Load medicines for selected cabinet
      if (_selectedCabinetId != null) {
        _allMedicines = await _medicineRepo.getMedicinesWithInventory(_selectedCabinetId!);
      } else {
        _allMedicines = [];
        // Load all cabinets' medicines
        for (final cabinet in _cabinets) {
          final medicines = await _medicineRepo.getMedicinesWithInventory(cabinet.id);
          _allMedicines.addAll(medicines);
        }
      }

      // Calculate counts per group
      _groups = _buildGroupsWithCounts(medicineGroups);
      
      // Calculate totals
      _totalMedicines = _allMedicines.length;
      _expiringCount = _allMedicines.where((m) => m.isExpiringSoon).length;
      _expiredCount = _allMedicines.where((m) => m.isExpired).length;

      // Apply filter
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading home data: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  List<MedicineGroupUi> _buildGroupsWithCounts(List<MedicineGroup> groups) {
    final result = <MedicineGroupUi>[];
    
    for (final group in groups) {
      final medicines = _allMedicines.where((m) => m.medicine.groupId == group.id).toList();
      
      if (medicines.isNotEmpty) {
        result.add(MedicineGroupUi(
          id: group.id,
          label: group.label,
          iconKey: group.iconKey,
          colorKey: group.colorKey,
          medicineCount: medicines.length,
          expiringCount: medicines.where((m) => m.isExpiringSoon).length,
          expiredCount: medicines.where((m) => m.isExpired).length,
        ));
      }
    }
    
    return result;
  }

  void _applyFilter() {
    switch (_selectedFilter) {
      case GroupFilter.all:
        _filteredGroups = List.from(_groups);
        break;
      case GroupFilter.expiringSoon:
        _filteredGroups = _groups.where((g) => g.hasAlerts).toList();
        break;
      case GroupFilter.adults:
        // Filter medicines by adult category
        final adultMeds = _allMedicines.where((m) => !m.medicine.isForChildren).toList();
        _filteredGroups = _filterGroupsByMedicines(adultMeds);
        break;
      case GroupFilter.children:
        final childMeds = _allMedicines.where((m) => m.medicine.isForChildren).toList();
        _filteredGroups = _filterGroupsByMedicines(childMeds);
        break;
      case GroupFilter.otc:
        final otcMeds = _allMedicines.where((m) => !m.medicine.isPrescription).toList();
        _filteredGroups = _filterGroupsByMedicines(otcMeds);
        break;
      case GroupFilter.prescription:
        final rxMeds = _allMedicines.where((m) => m.medicine.isPrescription).toList();
        _filteredGroups = _filterGroupsByMedicines(rxMeds);
        break;
    }
  }

  List<MedicineGroupUi> _filterGroupsByMedicines(List<MedicineWithInventory> medicines) {
    final groupIds = medicines.map((m) => m.medicine.groupId).toSet();
    return _groups.where((g) => groupIds.contains(g.id)).toList();
  }

  void onCabinetChange(int? cabinetId) {
    _selectedCabinetId = cabinetId;
    loadData();
  }

  void onFilterChange(GroupFilter filter) {
    _selectedFilter = filter;
    _applyFilter();
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadData();
  }
}

/// Provider for Home state
class HomeStateProvider extends InheritedNotifier<HomeState> {
  const HomeStateProvider({
    required HomeState state,
    required super.child,
    super.key,
  }) : super(notifier: state);

  static HomeState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<HomeStateProvider>();
    return provider!.notifier!;
  }

  static HomeState? maybeOf(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<HomeStateProvider>();
    return provider?.notifier;
  }
}
