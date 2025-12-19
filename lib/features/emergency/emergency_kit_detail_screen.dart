import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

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
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(copy.kitAddItem),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            hintText: copy.kitItemNameHint,
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(copy.dialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            child: Text(copy.kitAdd),
          ),
        ],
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(copy.kitDeleteItemTitle),
        content: Text(copy.kitDeleteItemMessage(item.categoryLabel)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(copy.kitDeleteConfirm),
          ),
        ],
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning, color: Colors.red, size: 48),
        title: Text(copy.kitDeleteTitle),
        content: Text(copy.kitDeleteMessage(_kitWithItems?.kit.name ?? '')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.dialogCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(copy.kitDeleteConfirm),
          ),
        ],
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

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;

    return Scaffold(
      backgroundColor: isDark ? voidBlack : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _kitWithItems?.kit.name ?? copy.kitDetailTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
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
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: Text(copy.kitAddItem),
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
                    color: textColor.withValues(alpha: 0.6),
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
                      Icon(Icons.inventory_2_outlined, size: 48, color: textColor.withValues(alpha: 0.3)),
                      const SizedBox(height: 8),
                      Text(
                        copy.kitEmptyItems,
                        style: TextStyle(color: textColor.withValues(alpha: 0.5)),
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
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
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
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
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
    return Dismissible(
      key: Key('item_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteItem(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
        ),
        child: CheckboxListTile(
          value: item.isChecked,
          onChanged: (_) => _toggleItemChecked(item),
          title: Text(
            item.categoryLabel,
            style: TextStyle(
              decoration: item.isChecked ? TextDecoration.lineThrough : null,
              color: item.isChecked 
                  ? (isDark ? Colors.white : Colors.black).withValues(alpha: 0.4)
                  : null,
            ),
          ),
          subtitle: item.requiredQuantity > 1 
              ? Text('Qty: ${item.requiredQuantity}')
              : null,
          secondary: Icon(
            item.isChecked ? Icons.check_circle : Icons.circle_outlined,
            color: item.isChecked ? Colors.green : Colors.grey,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
