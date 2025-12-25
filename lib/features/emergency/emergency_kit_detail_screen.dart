import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_ui.dart';

/// Emergency Kit Detail Screen - View and manage kit items
class EmergencyKitDetailScreen extends StatefulWidget {
  const EmergencyKitDetailScreen({super.key, required this.kitId});

  final int kitId;
  static const routeName = '/emergency-kit/detail';

  @override
  State<EmergencyKitDetailScreen> createState() => _EmergencyKitDetailScreenState();
}

class _EmergencyKitDetailScreenState extends State<EmergencyKitDetailScreen> {
  bool _isLoading = true;
  EmergencyKitWithItems? _kitWithItems;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final repo = EmergencyKitRepository();
      _kitWithItems = await repo.getKitWithItems(widget.kitId);
    } catch (e) {
      debugPrint('Error loading kit: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _toggleItemChecked(KitItem item) async {
    try {
      final repo = EmergencyKitRepository();
      await repo.toggleItemChecked(item.id);
      _loadData();
    } catch (e) {
      debugPrint('Error toggling item: $e');
    }
  }

  Future<void> _addItem() async {
    final copy = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    
    final result = await showGlassDialog<String>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.kitAddItem,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: copy.kitItemNameHint,
                filled: true,
                fillColor: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(copy.dialogCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassButton(
                    onPressed: () => Navigator.pop(context, nameController.text.trim()),
                    text: copy.kitAdd,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (result != null && result.isNotEmpty && _kitWithItems != null) {
      try {
        final repo = EmergencyKitRepository();
        await repo.insertItem(
          KitItem(
            kitId: _kitWithItems!.kit.id,
            categoryLabel: result,
            isChecked: false,
            requiredQuantity: 1,
          ),
        );
        _loadData();
      } catch (e) {
        debugPrint('Error adding item: $e');
      }
    }
  }

  Future<void> _deleteItem(KitItem item) async {
    final copy = AppLocalizations.of(context)!;
    final confirmed = await showGlassDialog<bool>(
      context: context,
      child: GlassConfirmDialog(
        title: copy.kitDeleteItemTitle,
        message: copy.kitDeleteItemMessage(item.categoryLabel),
        confirmText: copy.kitDeleteConfirm,
        cancelText: copy.dialogCancel,
        isDestructive: true,
      ),
    );

    if (confirmed == true) {
      try {
        final repo = EmergencyKitRepository();
        await repo.deleteItem(item.id);
        _loadData();
      } catch (e) {
        debugPrint('Error deleting item: $e');
      }
    }
  }

  Future<void> _deleteKit() async {
    final copy = AppLocalizations.of(context)!;
    final confirmed = await showGlassDialog<bool>(
      context: context,
      child: GlassConfirmDialog(
        title: copy.kitDeleteTitle,
        message: copy.kitDeleteMessage(_kitWithItems?.kit.name ?? ''),
        confirmText: copy.kitDeleteConfirm,
        cancelText: copy.dialogCancel,
        isDestructive: true,
      ),
    );

    if (confirmed == true) {
      try {
        final repo = EmergencyKitRepository();
        await repo.deleteKit(widget.kitId);
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        debugPrint('Error deleting kit: $e');
      }
    }
  }

  Future<void> _syncWithCabinet() async {
    final copy = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      final repo = EmergencyKitRepository();
      final count = await repo.syncKitWithCabinet(widget.kitId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(copy.kitSyncSuccess(count)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      await _loadData();
    } catch (e) {
      debugPrint('Error syncing kit: $e');
      setState(() => _isLoading = false);
    }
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
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _kitWithItems?.kit.name ?? copy.kitDetailTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: Colors.blue),
            tooltip: copy.kitSync,
            onPressed: _syncWithCabinet,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _deleteKit,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _kitWithItems == null
              ? Center(child: Text(copy.kitNotFound))
              : _buildContent(copy, isDark, textColor),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'emergency_item_add_fab',
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: Text(copy.kitAddItem),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildContent(AppLocalizations copy, bool isDark, Color textColor) {
    final items = _kitWithItems!.items;
    final progress = _kitWithItems!.progress;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress card
            _buildProgressCard(copy, isDark, progress),
            const SizedBox(height: 24),

            // Items header
            Row(
              children: [
                Text(
                  copy.kitItems,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.where((i) => i.isChecked).length}/${items.length}',
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Items list
            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 48, color: textColor.withOpacity(0.3)),
                      const SizedBox(height: 8),
                      Text(
                        copy.kitEmptyItems,
                        style: TextStyle(color: textColor.withOpacity(0.5)),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...items.map((item) => _buildItemTile(item, isDark)),
            
            const SizedBox(height: 80), // FAB padding
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(AppLocalizations copy, bool isDark, double progress) {
    final color = progress == 1.0 ? Colors.green : Colors.blue;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
                  color: color,
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  progress == 1.0 ? copy.kitFullyPacked : copy.kitPackingProgress,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  progress == 1.0 
                      ? copy.kitReadyToGo
                      : copy.kitItemsRemaining(_kitWithItems!.items.where((i) => !i.isChecked).length),
                  style: TextStyle(
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTile(KitItem item, bool isDark) {
    final hasWarning = !item.isInStock || item.isExpired;
    final warningColor = item.isExpired ? Colors.red : Colors.orange;

    return Dismissible(
      key: Key('item_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteItem(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasWarning 
                ? warningColor.withOpacity(0.5)
                : (isDark ? Colors.white : Colors.black).withOpacity(0.1),
            width: hasWarning ? 2 : 1,
          ),
        ),
        child: CheckboxListTile(
          value: item.isChecked,
          onChanged: (_) => _toggleItemChecked(item),
          activeColor: Theme.of(context).colorScheme.primary,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  item.categoryLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: item.isChecked ? TextDecoration.lineThrough : null,
                    color: item.isChecked 
                        ? (isDark ? Colors.white : Colors.black).withOpacity(0.4)
                        : (isDark ? Colors.white : Colors.black),
                  ),
                ),
              ),
              if (hasWarning)
                Tooltip(
                  message: item.isExpired ? 'Expired in cabinet' : 'Low stock in cabinet',
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: warningColor,
                    size: 20,
                  ),
                ),
            ],
          ),
          subtitle: item.requiredQuantity > 1 || hasWarning
              ? Text(
                  item.isExpired 
                      ? 'Expired' 
                      : !item.isInStock 
                          ? 'Out of stock in cabinet'
                          : 'Required: ${item.requiredQuantity}',
                  style: TextStyle(
                    color: hasWarning ? warningColor : null,
                    fontSize: 12,
                  ),
                )
              : null,
          secondary: Icon(
            item.isChecked ? Icons.check_circle : Icons.circle_outlined,
            color: item.isChecked ? Colors.green : (isDark ? Colors.white : Colors.black).withOpacity(0.2),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}
