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
                                
                                // NEW Hero Dashboard (Consolidated)
                                _buildHeroSection(context, copy, isDark),
                                
                                SizedBox(height: AppSpacing.md),
                                
                                // Quick Services (Polished)
                                _buildQuickServices(context, copy, isDark),
                                
                                SizedBox(height: AppSpacing.md),
                                
                                // Smart Alerts (Expiring/Low Stock) - High priority
                                const SmartAlertsWidget(),
                                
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

  Widget _buildHeroSection(BuildContext context, AppLocalizations copy, bool isDark) {
    final theme = Theme.of(context);
    
    return Container(
      decoration: BoxDecoration(
        color: (isDark ? glassWhite : glassDark),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          // Top Part: Wellness Score & Summary
          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                // Integrated Health Twin (Compact Score Circle)
                const HealthTwinWidget(isCompact: true),
                
                SizedBox(width: AppSpacing.md),
                
                // Stats Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        copy.homeTitle, // Or "My Wellness"
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        copy.cabinetMedicinesCount(_state.totalMedicines),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Active Alerts Badge
                if (_state.hasAlerts)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_state.expiringCount + _state.expiredCount} ⚠️',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Divider
          Divider(
            height: 1, 
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08)
          ),
          
          // Bottom Part: Quick Stats Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSmallStat(
                  Icons.hourglass_empty_rounded, 
                  '${_state.expiringCount}', 
                  copy.homeFilterExpiringSoon,
                  Colors.orange,
                  isDark,
                ),
                _buildSmallStat(
                  Icons.error_outline_rounded, 
                  '${_state.expiredCount}', 
                  'Expired', 
                  Colors.red,
                  isDark,
                ),
                _buildSmallStat(
                  Icons.inventory_2_outlined, 
                  '${_state.cabinets.length}', 
                  'Cabinets', 
                  Colors.blue,
                  isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStat(IconData icon, String value, String label, Color color, bool isDark) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? textWhite : lightTextPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label.split(' ').first, // Keep it short
          style: TextStyle(
            fontSize: 10,
            color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
          ),
        ),
      ],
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
    
    // REDESIGN 2.0: Simplified FAB to reduce redundancy
    // "Scan" is already a main tab, and "Health Twin" is now in the Hero section.
    // The FAB focus is now pinned to "Quick Add" medicine.
    
    return FloatingActionButton.extended(
      onPressed: () => Navigator.pushNamed(context, '/add-medicine'),
      backgroundColor: theme.colorScheme.primary,
      icon: const Icon(Icons.add, color: Colors.white),
      label: Text(
        copy.homeFabAddMedicine,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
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
