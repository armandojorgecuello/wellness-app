import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../config/theme.dart';
import '../../../utils/haptic_feedback_helper.dart';
import '../../../models/weekly_challenge.dart';
import '../../../models/challenge_participant.dart';
import '../../providers/community_provider.dart';
import '../molecules/challenge_card.dart';
import '../molecules/shimmer_skeleton.dart';
import '../../pages/community/challenge_detail_page.dart';
import 'create_challenge_dialog.dart';

class ChallengesList extends ConsumerWidget {
  final String userId;

  const ChallengesList({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final challengesAsync = ref.watch(activeChallengesProvider);

    return Scaffold(
      body: challengesAsync.when(
        data: (challenges) {
          if (challenges.isEmpty) {
            return _buildEmptyState(context, l10n);
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(activeChallengesProvider);
            },
            child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: challenges.length,
            itemBuilder: (context, index) {
              final challenge = challenges[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300 + (index * 50)),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: _ChallengeCardWithProgress(
                        challenge: challenge,
                        userId: userId,
                        onTap: () {
                          HapticFeedbackHelper.lightImpact();
                          _navigateToChallenge(context, challenge);
                        },
                        onJoin: () {
                          HapticFeedbackHelper.mediumImpact();
                          _handleJoinChallenge(
                            context,
                            ref,
                            challenge,
                            userId,
                            l10n,
                          );
                        },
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
        error: (_, __) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              Text(l10n.errorLoadingData),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateChallengeDialog(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.createChallenge),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _showCreateChallengeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateChallengeDialog(
        onChallengeCreated: () {
          ref.invalidate(activeChallengesProvider);
        },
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
              'assets/icons/empty_challenges.svg',
              width: 150,
              height: 150,
              colorFilter: ColorFilter.mode(
                AppTheme.primaryColor.withValues(alpha: 0.6),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noChallengesActive,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.checkBackSoon,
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

  void _navigateToChallenge(BuildContext context, WeeklyChallenge challenge) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChallengeDetailPage(challenge: challenge),
      ),
    );
  }

  void _handleJoinChallenge(
    BuildContext context,
    WidgetRef ref,
    WeeklyChallenge challenge,
    String userId,
    AppLocalizations l10n,
  ) async {
    final participant = ChallengeParticipant(
      challengeId: challenge.id!,
      userId: userId,
      userName: 'User', // TODO: Get actual user name
      joinedAt: DateTime.now(),
    );

    await ref.read(challengeActionsProvider.notifier).joinChallenge(
      challenge.id!,
      participant,
    );

    ref.invalidate(activeChallengesProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.challengeJoined)),
      );
    }
  }
}

class _ChallengeCardWithProgress extends ConsumerWidget {
  final WeeklyChallenge challenge;
  final String userId;
  final VoidCallback onTap;
  final VoidCallback onJoin;

  const _ChallengeCardWithProgress({
    required this.challenge,
    required this.userId,
    required this.onTap,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final participationAsync = ref.watch(
      userChallengeParticipationProvider(challenge.id!, userId),
    );

    return participationAsync.when(
      data: (participant) => ChallengeCard(
        challenge: challenge,
        isParticipating: participant != null,
        userProgress: participant?.currentProgress,
        onTap: onTap,
        onJoin: participant == null ? onJoin : null,
      ),
      loading: () => ChallengeCard(
        challenge: challenge,
        onTap: onTap,
      ),
      error: (_, __) => ChallengeCard(
        challenge: challenge,
        onTap: onTap,
        onJoin: onJoin,
      ),
    );
  }
}
