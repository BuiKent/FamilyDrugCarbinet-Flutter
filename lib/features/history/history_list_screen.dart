import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// History List Screen - Shows medication usage history
class HistoryListScreen extends StatefulWidget {
  const HistoryListScreen({super.key});

  static const routeName = '/history';

  @override
  State<HistoryListScreen> createState() => _HistoryListScreenState();
}

class _HistoryListScreenState extends State<HistoryListScreen> {
  bool _isLoading = true;
  UsageActionType? _filterType;
  
  List<UsageLogWithMedicine> _allLogs = [];
  Map<String, List<UsageLogWithMedicine>> _groupedLogs = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final historyRepo = HistoryRepository();
      _allLogs = await historyRepo.getRecentWithDetails(limit: 200);
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading history: $e');
    }
    setState(() => _isLoading = false);
  }

  void _applyFilter() {
    var filtered = _allLogs;
    
    if (_filterType != null) {
      filtered = _allLogs.where((log) => log.actionType == _filterType).toList();
    }
    
    // Group by date
    _groupedLogs = {};
    for (final log in filtered) {
      final dateKey = DateFormat('yyyy-MM-dd').format(log.at);
      _groupedLogs.putIfAbsent(dateKey, () => []);
      _groupedLogs[dateKey]!.add(log);
    }
    setState(() {});
  }

  void _setFilter(UsageActionType? type) {
    _filterType = type;
    _applyFilter();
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
          copy.historyTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          _buildFilterChips(copy, isDark),
          
          // History list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _groupedLogs.isEmpty
                    ? _buildEmptyState(copy, textColor)
                    : _buildHistoryList(copy, isDark, textColor),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(AppLocalizations copy, bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: Text(copy.historyFilterAll),
            selected: _filterType == null,
            onSelected: (selected) => _setFilter(null),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(copy.historyFilterTake),
            selected: _filterType == UsageActionType.take,
            onSelected: (selected) => _setFilter(selected ? UsageActionType.take : null),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(copy.historyFilterAdd),
            selected: _filterType == UsageActionType.addStock,
            onSelected: (selected) => _setFilter(selected ? UsageActionType.addStock : null),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(copy.historyFilterDispose),
            selected: _filterType == UsageActionType.dispose,
            onSelected: (selected) => _setFilter(selected ? UsageActionType.dispose : null),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations copy, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_outlined,
            size: 64,
            color: textColor.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            copy.historyEmpty,
            style: TextStyle(color: textColor.withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(AppLocalizations copy, bool isDark, Color textColor) {
    final sortedDates = _groupedLogs.keys.toList()..sort((a, b) => b.compareTo(a));
    
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: sortedDates.length,
        itemBuilder: (context, index) {
          final dateKey = sortedDates[index];
          final logs = _groupedLogs[dateKey]!;
          final date = DateTime.parse(dateKey);
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _formatDateHeader(date, copy),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ),
              // Log items
              ...logs.map((log) => _HistoryLogCard(log: log, isDark: isDark)),
            ],
          );
        },
      ),
    );
  }

  String _formatDateHeader(DateTime date, AppLocalizations copy) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) {
      return copy.historyToday;
    } else if (dateOnly == yesterday) {
      return copy.historyYesterday;
    } else {
      return DateFormat('EEEE, d MMM').format(date);
    }
  }
}

class _HistoryLogCard extends StatelessWidget {
  final UsageLogWithMedicine log;
  final bool isDark;

  const _HistoryLogCard({
    required this.log,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    // Icon and color based on action type
    IconData icon;
    Color color;
    String actionLabel;
    
    switch (log.actionType) {
      case UsageActionType.take:
        icon = Icons.medication;
        color = Colors.green;
        actionLabel = copy.historyActionTake;
        break;
      case UsageActionType.addStock:
        icon = Icons.add_circle_outline;
        color = Colors.blue;
        actionLabel = copy.historyActionAdd;
        break;
      case UsageActionType.dispose:
        icon = Icons.delete_outline;
        color = Colors.orange;
        actionLabel = copy.historyActionDispose;
        break;
      case UsageActionType.expired:
        icon = Icons.warning_rounded;
        color = Colors.red;
        actionLabel = copy.historyActionExpired;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Action icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.medicineName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      actionLabel,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (log.amount != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '${log.amount!.toStringAsFixed(0)} ${log.unit ?? ''}',
                        style: TextStyle(
                          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
                if (log.memberName != null)
                  Text(
                    '→ ${log.memberName}',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          
          // Time
          Text(
            DateFormat('HH:mm').format(log.at),
            style: TextStyle(
              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
