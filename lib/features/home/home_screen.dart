import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/notification_bell.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import 'home_state.dart';
import 'widgets/health_twin_widget.dart';
import 'widgets/smart_alerts_widget.dart';

/// Home Screen - Family Drug Cabinet with enhanced UI
/// Main landing page showing medicine groups in a glass cabinet layout
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home/main';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeState _state;
  bool _fabExpanded = false;

  @override
  void initState() {
    super.initState();
    _state = HomeState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return HomeStateProvider(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: _buildExpandableFAB(context, copy),
            body: SafeArea(
              child: _state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _state.refresh,
                      child: CustomScrollView(
                        slivers: [
                          // App Bar
                          _buildAppBar(context, copy, isDark, textColor),
                          
                          // Content
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                  SizedBox(height: AppSpacing.sm),
                                
                                // Summary Card
                                _buildSummaryCard(context, copy, isDark),
                                
                                SizedBox(height: AppSpacing.md),
                                
                                // Quick Services
                                _buildQuickServices(context, copy, isDark),
                                
                                SizedBox(height: AppSpacing.md),
                                
                                // Smart Alerts (Expiring/Low Stock)
                                const SmartAlertsWidget(),
                                
                                // Health Twin - Cabinet Completeness
                                const HealthTwinWidget(),
                                
                                  SizedBox(height: AppSpacing.md),
                                
                                // Cabinet Selector
                                if (_state.cabinets.isNotEmpty) ...[
                                  _buildCabinetSelector(context, copy),
                                  SizedBox(height: AppSpacing.md),
                                ],
                                
                                // Filter Chips
                                _buildFilterChips(context, copy, isDark),
                                
                                SizedBox(height: AppSpacing.lg),
                              ]),
                            ),
                          ),
                          
                          // Medicine Groups Grid
                          _buildGroupsGrid(context, copy, isDark),
                          
                          // Bottom padding for FAB
                          const SliverToBoxAdapter(
                            child: SizedBox(height: 100),
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AppLocalizations copy, bool isDark, Color textColor) {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text(
        copy.homeTitle,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      actions: [
        // Search button
        IconButton(
          icon: Icon(Icons.search, color: textColor),
          onPressed: () {
            Navigator.pushNamed(context, '/search');
          },
          tooltip: copy.homeSearch,
        ),
        // Notification bell with dropdown
        NotificationBell(iconColor: textColor),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, AppLocalizations copy, bool isDark) {
    final theme = Theme.of(context);
    
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: (isDark ? glassWhite : glassDark),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.medical_services_rounded,
              color: theme.colorScheme.primary,
              size: AppIconSize.compact + 2, // 14dp
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          // Stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.cabinetMedicinesCount(_state.totalMedicines),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (_state.expiringCount > 0) ...[
                      Icon(Icons.warning_amber_rounded, 
                        size: 14, 
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        copy.cabinetExpiringSoon(_state.expiringCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.orange.shade700,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (_state.expiredCount > 0) ...[
                      Icon(Icons.error_outline_rounded, 
                        size: 14, 
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        copy.cabinetExpired(_state.expiredCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickServices(BuildContext context, AppLocalizations copy, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: _ServiceCard(
            label: copy.settingsFamilyMembers,
            icon: Icons.people_outline_rounded,
            color: Colors.blue,
            isDark: isDark,
            onTap: () => Navigator.pushNamed(context, '/family-members'),
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ServiceCard(
            label: copy.settingsEmergencyKits,
            icon: Icons.backpack_outlined,
            color: Colors.orange,
            isDark: isDark,
            onTap: () => Navigator.pushNamed(context, '/emergency-kits'),
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ServiceCard(
            label: copy.drugRefTitle,
            icon: Icons.menu_book_outlined,
            color: Colors.teal,
            isDark: isDark,
            onTap: () => Navigator.pushNamed(context, '/drug-reference'),
          ),
        ),
      ],
    );
  }

  Widget _buildCabinetSelector(BuildContext context, AppLocalizations copy) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // All cabinets chip
          _CabinetChip(
            label: copy.homeCabinetAll,
            isSelected: _state.selectedCabinetId == null,
            onTap: () => _state.onCabinetChange(null),
          ),
          const SizedBox(width: 8),
          // Individual cabinets
          ..._state.cabinets.map((cabinet) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _CabinetChip(
              label: cabinet.name,
              isSelected: _state.selectedCabinetId == cabinet.id,
              onTap: () => _state.onCabinetChange(cabinet.id),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, AppLocalizations copy, bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChipWidget(
            label: copy.homeFilterAll,
            isSelected: _state.selectedFilter == GroupFilter.all,
            onTap: () => _state.onFilterChange(GroupFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: copy.homeFilterExpiringSoon,
            isSelected: _state.selectedFilter == GroupFilter.expiringSoon,
            onTap: () => _state.onFilterChange(GroupFilter.expiringSoon),
            color: Colors.orange,
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: copy.homeFilterAdults,
            isSelected: _state.selectedFilter == GroupFilter.adults,
            onTap: () => _state.onFilterChange(GroupFilter.adults),
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: copy.homeFilterChildren,
            isSelected: _state.selectedFilter == GroupFilter.children,
            onTap: () => _state.onFilterChange(GroupFilter.children),
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: copy.homeFilterOtc,
            isSelected: _state.selectedFilter == GroupFilter.otc,
            onTap: () => _state.onFilterChange(GroupFilter.otc),
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: copy.homeFilterPrescription,
            isSelected: _state.selectedFilter == GroupFilter.prescription,
            onTap: () => _state.onFilterChange(GroupFilter.prescription),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsGrid(BuildContext context, AppLocalizations copy, bool isDark) {
    if (_state.filteredGroups.isEmpty) {
      return SliverToBoxAdapter(
        child: _buildEmptyState(context, copy, isDark),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.1,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final group = _state.filteredGroups[index];
            return _MedicineGroupCard(
              group: group,
              onTap: () {
                Navigator.pushNamed(context, '/group', arguments: {'groupId': group.id, 'groupLabel': group.label});
              },
            );
          },
          childCount: _state.filteredGroups.length,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations copy, bool isDark) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.medical_services_outlined,
            size: 32,
            color: theme.colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            _state.groups.isEmpty
                ? copy.homeEmptyCabinet
                : copy.homeEmptyFilter,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/add-medicine');
            },
            icon: const Icon(Icons.add),
            label: Text(copy.homeAddFirstMedicine),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableFAB(BuildContext context, AppLocalizations copy) {
    final theme = Theme.of(context);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Expandable options
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _fabExpanded ? 180 : 0,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _fabExpanded ? 1.0 : 0.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Health Twin
                _FabOption(
                  label: copy.homeFabHealthTwin,
                  icon: Icons.favorite_rounded,
                  color: theme.colorScheme.tertiary,
                  onTap: () {
                    setState(() => _fabExpanded = false);
                    Navigator.pushNamed(context, '/health-twin');
                  },
                ),
                const SizedBox(height: 12),
                // Scan Cabinet
                _FabOption(
                  label: copy.homeFabScanCabinet,
                  icon: Icons.camera_alt_rounded,
                  color: theme.colorScheme.secondary,
                  onTap: () {
                    setState(() => _fabExpanded = false);
                    Navigator.pushNamed(context, '/cabinet-scan');
                  },
                ),
                const SizedBox(height: 12),
                // Add Manual
                _FabOption(
                  label: copy.homeFabAddManual,
                  icon: Icons.add_rounded,
                  color: theme.colorScheme.primary,
                  onTap: () {
                    setState(() => _fabExpanded = false);
                    Navigator.pushNamed(context, '/add-medicine');
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        // Main FAB - Wrapped with Semantics for TalkBack/VoiceOver
        Semantics(
          button: true,
          label: _fabExpanded ? copy.homeFabClose : copy.homeFabAddMedicine,
          hint: _fabExpanded ? 'Double tap to close menu' : 'Double tap to open add medicine menu',
          child: FloatingActionButton(
            onPressed: () => setState(() => _fabExpanded = !_fabExpanded),
            backgroundColor: theme.colorScheme.primary,
            child: AnimatedRotation(
              duration: const Duration(milliseconds: 200),
              turns: _fabExpanded ? 0.125 : 0,
              child: Icon(
                _fabExpanded ? Icons.close : Icons.add,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============ HELPER WIDGETS ============

class _CabinetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CabinetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: theme.colorScheme.primaryContainer,
      checkmarkColor: theme.colorScheme.onPrimaryContainer,
    );
  }
}

class _FilterChipWidget extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChipWidget({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipColor = color ?? theme.colorScheme.primary;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: chipColor.withValues(alpha: 0.2),
      labelStyle: isSelected 
          ? TextStyle(color: chipColor, fontWeight: FontWeight.w600)
          : null,
    );
  }
}

class _MedicineGroupCard extends StatelessWidget {
  final MedicineGroupUi group;
  final VoidCallback onTap;

  const _MedicineGroupCard({
    required this.group,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: (isDark ? glassWhite : glassDark),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon & Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getGroupColor(group.colorKey).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getGroupIcon(group.iconKey),
                    color: _getGroupColor(group.colorKey),
                    size: AppIconSize.compact,
                  ),
                ),
                if (group.hasAlerts)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '⚠️',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
            const Spacer(),
            // Label
            Text(
              group.label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Count
            Text(
              '${group.medicineCount}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getGroupColor(String colorKey) {
    switch (colorKey) {
      case 'red':
        return Colors.red;
      case 'orange':
        return Colors.orange;
      case 'green':
        return Colors.green;
      case 'purple':
        return Colors.purple;
      case 'pink':
        return Colors.pink;
      case 'teal':
        return Colors.teal;
      case 'indigo':
        return Colors.indigo;
      case 'blue':
      default:
        return Colors.blue;
    }
  }

  IconData _getGroupIcon(String iconKey) {
    switch (iconKey) {
      case 'heart':
        return Icons.favorite_rounded;
      case 'stomach':
        return Icons.restaurant_rounded;
      case 'allergy':
        return Icons.air_rounded;
      case 'antibiotic':
        return Icons.science_rounded;
      case 'respiratory':
        return Icons.air_rounded;
      case 'vitamin':
        return Icons.wb_sunny_rounded;
      case 'emergency':
        return Icons.local_hospital_rounded;
      case 'skin':
        return Icons.face_rounded;
      case 'kids':
        return Icons.child_care_rounded;
      case 'pill':
      default:
        return Icons.medication_rounded;
    }
  }
}

class _FabOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FabOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        const SizedBox(width: 8),
        FloatingActionButton.small(
          heroTag: label,
          onPressed: onTap,
          backgroundColor: color,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2, horizontal: AppSpacing.xs),
        decoration: BoxDecoration(
          color: (isDark ? glassWhite : glassDark),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: AppIconSize.md,
            ),
            const SizedBox(height: 6),
            Text(
              label.split(' ').first, // Use first word for compactness
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
