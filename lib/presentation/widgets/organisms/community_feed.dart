import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../config/theme.dart';
import '../../../utils/haptic_feedback_helper.dart';
import '../../providers/community_provider.dart';
import '../molecules/community_post_card.dart';
import '../molecules/shimmer_skeleton.dart';

class CommunityFeed extends ConsumerWidget {
  final String userId;

  const CommunityFeed({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final postsAsync = ref.watch(communityPostsProvider);

    return postsAsync.when(
      data: (posts) {
        if (posts.isEmpty) {
          return _buildEmptyState(context, l10n);
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(communityPostsProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300 + (index * 50)),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: CommunityPostCard(
                        post: post,
                        currentUserId: userId,
                        onLike: () {
                          HapticFeedbackHelper.selectionClick();
                          _handleLike(ref, post.id!, userId);
                        },
                        onDelete: post.authorId == userId
                            ? () {
                                HapticFeedbackHelper.mediumImpact();
                                _handleDelete(context, ref, post.id!, l10n);
                              }
                            : null,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
      loading: () => const ShimmerList(itemCount: 3),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(l10n.errorLoadingData),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/empty_community.svg',
              width: 150,
              height: 150,
              colorFilter: ColorFilter.mode(
                AppTheme.primaryColor.withValues(alpha: 0.6),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noPostsYet,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.beFirstToShare,
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _handleLike(WidgetRef ref, String postId, String userId) {
    ref.read(postActionsProvider.notifier).toggleLike(postId, userId);
  }

  void _handleDelete(
    BuildContext context,
    WidgetRef ref,
    String postId,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteGoalConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(postActionsProvider.notifier).deletePost(postId);
              Navigator.pop(context);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
