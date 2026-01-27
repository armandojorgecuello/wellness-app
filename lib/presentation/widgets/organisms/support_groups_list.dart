import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../models/support_group.dart';
import '../../providers/community_provider.dart';
import '../molecules/support_group_card.dart';
import '../../pages/community/group_detail_page.dart';
import 'create_support_group_dialog.dart';

class SupportGroupsList extends ConsumerWidget {
  final String userId;

  const SupportGroupsList({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final userGroupsAsync = ref.watch(userGroupsProvider(userId));
    final publicGroupsAsync = ref.watch(publicGroupsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userGroupsProvider(userId));
          ref.invalidate(publicGroupsProvider);
        },
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // My Groups Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.myGroups,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            userGroupsAsync.when(
              data: (groups) {
                if (groups.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.group_outlined,
                              size: 48,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noGroupsYet,
                              style: const TextStyle(color: AppTheme.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return Column(
                  children: groups.map((group) => SupportGroupCard(
                    group: group,
                    currentUserId: userId,
                    onTap: () => _navigateToGroup(context, group),
                  )).toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.errorLoadingData),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Suggested Groups Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.suggestedGroups,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            publicGroupsAsync.when(
              data: (groups) {
                // Filter out groups user is already in
                final suggestedGroups = groups
                    .where((g) => !g.isMember(userId))
                    .toList();

                if (suggestedGroups.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.explore_outlined,
                              size: 48,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.findGroups,
                              style: const TextStyle(color: AppTheme.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: suggestedGroups.map((group) => SupportGroupCard(
                    group: group,
                    currentUserId: userId,
                    onTap: () => _navigateToGroup(context, group),
                    onJoin: () => _handleJoinGroup(context, ref, group, userId, l10n),
                  )).toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.errorLoadingData),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroupDialog(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.createGroup),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateSupportGroupDialog(
        onGroupCreated: () {
          ref.invalidate(userGroupsProvider(userId));
          ref.invalidate(publicGroupsProvider);
        },
      ),
    );
  }

  void _navigateToGroup(BuildContext context, SupportGroup group) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupDetailPage(group: group),
      ),
    );
  }

  void _handleJoinGroup(
    BuildContext context,
    WidgetRef ref,
    SupportGroup group,
    String userId,
    AppLocalizations l10n,
  ) async {
    await ref.read(groupActionsProvider.notifier).joinGroup(group.id!, userId);
    ref.invalidate(userGroupsProvider(userId));
    ref.invalidate(publicGroupsProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.groupJoined)),
      );
    }
  }
}
