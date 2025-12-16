import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';

/// Family Members Screen - Manage family health profiles
class FamilyMembersScreen extends StatefulWidget {
  const FamilyMembersScreen({super.key});

  static const routeName = '/family';

  @override
  State<FamilyMembersScreen> createState() => _FamilyMembersScreenState();
}

class _FamilyMembersScreenState extends State<FamilyMembersScreen> {
  bool _isLoading = true;
  List<FamilyMember> _members = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final memberRepo = FamilyMemberRepository();
      _members = await memberRepo.getAll();
    } catch (e) {
      debugPrint('Error loading members: $e');
    }
    setState(() => _isLoading = false);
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
          copy.familyTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _members.isEmpty
              ? _buildEmptyState(copy, textColor)
              : _buildMembersList(isDark, copy),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Navigate to add member screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add member coming soon')),
          );
        },
        icon: const Icon(Icons.person_add),
        label: Text(copy.familyAdd),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations copy, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.family_restroom, size: 64, color: textColor.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(copy.familyEmpty, style: TextStyle(color: textColor.withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildMembersList(bool isDark, AppLocalizations copy) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _members.length,
        itemBuilder: (context, index) {
          final member = _members[index];
          return _MemberCard(member: member, isDark: isDark, copy: copy);
        },
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final FamilyMember member;
  final bool isDark;
  final AppLocalizations copy;

  const _MemberCard({required this.member, required this.isDark, required this.copy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final age = member.dateOfBirth != null
        ? DateTime.now().difference(member.dateOfBirth!).inDays ~/ 365
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
              child: Text(
                member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (age != null) ...[
                        Text(
                          copy.familyAge(age),
                          style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6)),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          member.relationship.name,
                          style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.3)),
          ],
        ),
      ),
    );
  }
}
