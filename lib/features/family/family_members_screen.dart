import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import 'add_family_member_screen.dart';
import '../../shared/widgets/glass_scaffold.dart';

/// Family Members Screen - View and manage family member profiles
class FamilyMembersScreen extends StatefulWidget {
  const FamilyMembersScreen({super.key});

  static const routeName = '/family-members';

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

  Future<void> _navigateToAdd() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddFamilyMemberScreen()),
    );
    if (result == true) {
      _loadData();
    }
  }

  Future<void> _navigateToEdit(FamilyMember member) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddFamilyMemberScreen(memberToEdit: member)),
    );
    if (result == true) {
      _loadData();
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
        title: Text(
          copy.familyTitle,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _members.isEmpty
              ? _buildEmptyState(copy, textColor)
              : _buildMembersList(isDark, copy),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'family_member_add_fab',
        onPressed: _navigateToAdd,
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
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _navigateToAdd,
            icon: const Icon(Icons.person_add),
            label: Text(copy.familyAdd),
          ),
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
          return _MemberCard(
            member: member, 
            isDark: isDark, 
            copy: copy,
            onTap: () => _navigateToEdit(member),
          );
        },
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final FamilyMember member;
  final bool isDark;
  final AppLocalizations copy;
  final VoidCallback onTap;

  const _MemberCard({
    required this.member, 
    required this.isDark, 
    required this.copy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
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
                        if (member.age != null) ...[
                          Text(
                            copy.familyAge(member.age!),
                            style: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.6)),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (member.isChild)
                          _buildTag(copy.familyChild, Colors.blue)
                        else if (member.isElderly)
                          _buildTag(copy.familyElderly, Colors.orange),
                      ],
                    ),
                    if (member.allergies != null && member.allergies!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.warning_amber, size: 14, color: Colors.orange.withValues(alpha: 0.8)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              member.allergies!,
                              style: TextStyle(
                                fontSize: 12, 
                                color: Colors.orange.withValues(alpha: 0.8),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.3)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, color: color)),
    );
  }
}
