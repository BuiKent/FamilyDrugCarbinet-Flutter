import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';

/// History List Screen - Shows medication usage history
class HistoryListScreen extends StatefulWidget {
  const HistoryListScreen({super.key});

  static const routeName = '/history-list';

  @override
  State<HistoryListScreen> createState() => _HistoryListScreenState();
}

class _HistoryListScreenState extends State<HistoryListScreen> {
  bool _isLoading = true;
  UsageActionType? _filterType;
  int? _filterMemberId;
  List<FamilyMember> _members = [];
  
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
      final memberRepo = FamilyMemberRepository();
      
      final logsFuture = historyRepo.getAllWithMedicine(limit: 500);
      final membersFuture = memberRepo.getAll();
      
      _allLogs = await logsFuture;
      _members = await membersFuture;

      
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading history: $e');
    }
    setState(() => _isLoading = false);
  }

  void _applyFilter() {
    var filtered = _allLogs;
    
    if (_filterType != null) {
      filtered = filtered.where((log) => log.actionType == _filterType).toList();
    }

    if (_filterMemberId != null) {
      filtered = filtered.where((log) => log.log.memberId == _filterMemberId).toList();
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

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          copy.historyTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share_rounded, color: textColor),
            onPressed: _exportHistory,
            tooltip: 'Export History',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(copy, isDark),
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
    return Column(
      children: [
        // Action Type Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
                selected: _filterType == UsageActionType.tookDose,
                onSelected: (selected) => _setFilter(selected ? UsageActionType.tookDose : null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(copy.historyFilterAdd),
                selected: _filterType == UsageActionType.addedStock,
                onSelected: (selected) => _setFilter(selected ? UsageActionType.addedStock : null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(copy.historyFilterDispose),
                selected: _filterType == UsageActionType.removedExpired,
                onSelected: (selected) => _setFilter(selected ? UsageActionType.removedExpired : null),
              ),
            ],
          ),
        ),
        // Member Filters
        if (_members.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                ActionChip(
                  avatar: Icon(Icons.people, size: 16, color: _filterMemberId == null ? Colors.white : Colors.grey),
                  label: Text('All Members'),
                  onPressed: () => setState(() { _filterMemberId = null; _applyFilter(); }),
                  backgroundColor: _filterMemberId == null ? electricCyan.withOpacity(0.2) : null,
                ),
                ..._members.map((m) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ActionChip(
                    label: Text(m.name),
                    onPressed: () => setState(() { _filterMemberId = m.id; _applyFilter(); }),
                    backgroundColor: _filterMemberId == m.id ? electricCyan.withOpacity(0.2) : null,
                    side: _filterMemberId == m.id ? BorderSide(color: electricCyan) : null,
                  ),
                )),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(AppLocalizations copy, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_outlined, size: 64, color: textColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(copy.historyEmpty, style: TextStyle(color: textColor.withOpacity(0.5))),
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _formatDateHeader(date, copy),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
              ...logs.map((log) => _HistoryLogCard(logWithMedicine: log, isDark: isDark)),
            ],
          );
        },
      ),
    );
  }

  Future<void> _exportHistory() async {
    if (_allLogs.isEmpty) return;
    
    final copy = AppLocalizations.of(context)!;
    
    // Create CSV content
    final buffer = StringBuffer();
    buffer.writeln('Date,Time,Medicine,Action,Amount,Unit');
    
    for (final log in _allLogs) {
      final date = DateFormat('yyyy-MM-dd').format(log.at);
      final time = DateFormat('HH:mm').format(log.at);
      final action = log.actionType.name;
      buffer.writeln('$date,$time,"${log.medicineName}",$action,${log.amount ?? ''},${log.unit ?? ''}');
    }
    
    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: 'Family Drug Cabinet History - ${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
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
  final UsageLogWithMedicine logWithMedicine;
  final bool isDark;

  const _HistoryLogCard({required this.logWithMedicine, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    
    IconData icon;
    Color color;
    String actionLabel;
    
    switch (logWithMedicine.actionType) {
      case UsageActionType.tookDose:
        icon = Icons.medication;
        color = Colors.green;
        actionLabel = copy.historyActionTake;
        break;
      case UsageActionType.addedStock:
        icon = Icons.add_circle_outline;
        color = Colors.blue;
        actionLabel = copy.historyActionAdd;
        break;
      case UsageActionType.removedExpired:
        icon = Icons.delete_outline;
        color = Colors.orange;
        actionLabel = copy.historyActionDispose;
        break;
      case UsageActionType.editedInfo:
        icon = Icons.edit;
        color = Colors.grey;
        actionLabel = copy.historyActionExpired;
        break;
      default:
        icon = Icons.circle;
        color = Colors.grey;
        actionLabel = 'Unknown';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  logWithMedicine.medicineName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      actionLabel,
                      style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    if (logWithMedicine.amount != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '${logWithMedicine.amount!.toStringAsFixed(0)} ${logWithMedicine.unit ?? ''}',
                        style: TextStyle(
                          color: (isDark ? Colors.white : Colors.black).withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Text(
            DateFormat('HH:mm').format(logWithMedicine.at),
            style: TextStyle(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
