import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../models/support_group.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../molecules/group_post_card.dart';
import 'create_group_post_dialog.dart';

class GroupFeed extends ConsumerWidget {
  final SupportGroup group;

  const GroupFeed({
    super.key,
    required this.group,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);
    final postsAsync = ref.watch(groupPostsProvider(group.id!));

    return authState.when(
      data: (state) {
        if (state.user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final userId = state.user!.uid;

        return Column(
          children: [
            // Create Post Button
            Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _showCreatePostDialog(context, ref, userId),
                icon: const Icon(Icons.add),
                label: Text(l10n.createPost),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),

            // Posts List
            Expanded(
              child: postsAsync.when(
                data: (posts) {
                  if (posts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.feed_outlined,
                            size: 64,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.noPostsYet,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.beFirstToShare,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(groupPostsProvider(group.id!));
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return GroupPostCard(
                          post: post,
                          currentUserId: userId,
                          onLike: () => _toggleLike(ref, group.id!, post.id!, userId),
                          onDelete: () => _deletePost(context, ref, group.id!, post.id!),
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.errorLoadingData,
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(groupPostsProvider(group.id!));
                        },
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(
        child: Icon(Icons.error, color: Colors.red),
      ),
    );
  }

  void _showCreatePostDialog(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) {
    showDialog(
      context: context,
      builder: (context) => CreateGroupPostDialog(
        group: group,
        userId: userId,
        onPostCreated: () {
          ref.invalidate(groupPostsProvider(group.id!));
        },
      ),
    );
  }

  void _toggleLike(WidgetRef ref, String groupId, String postId, String userId) {
    ref.read(groupPostActionsProvider.notifier).toggleLike(groupId, postId, userId);
  }

  void _deletePost(
    BuildContext context,
    WidgetRef ref,
    String groupId,
    String postId,
  ) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deletePost),
        content: Text(l10n.deletePostConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(groupPostActionsProvider.notifier).deletePost(groupId, postId);
              if (context.mounted) {
                Navigator.pop(context);
                ref.invalidate(groupPostsProvider(groupId));
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}
