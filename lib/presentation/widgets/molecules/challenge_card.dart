import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../utils/haptic_feedback_helper.dart';
import '../../../models/weekly_challenge.dart';

class ChallengeCard extends StatelessWidget {
  final WeeklyChallenge challenge;
  final bool isParticipating;
  final double? userProgress;
  final VoidCallback? onTap;
  final VoidCallback? onJoin;

  const ChallengeCard({
    super.key,
    required this.challenge,
    this.isParticipating = false,
    this.userProgress,
    this.onTap,
    this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final daysRemaining = challenge.daysRemaining;
    final progressPercent = userProgress != null
        ? (userProgress! / challenge.targetValue).clamp(0.0, 1.0)
        : 0.0;

    return Hero(
      tag: 'challenge_${challenge.id ?? challenge.title}',
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: () {
            if (onTap != null) {
              HapticFeedbackHelper.lightImpact();
              onTap!();
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getChallengeColor(challenge.type).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getChallengeIcon(challenge.type),
                      color: _getChallengeColor(challenge.type),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          challenge.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.timer,
                              size: 14,
                              color: daysRemaining <= 2
                                  ? Colors.orange
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.daysRemaining(daysRemaining),
                              style: TextStyle(
                                color: daysRemaining <= 2
                                    ? Colors.orange
                                    : AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.people,
                              size: 14,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${challenge.participantsCount}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Description
              Text(
                challenge.description,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Target
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.flag,
                      size: 16,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${l10n.target}: ${challenge.targetValue.toInt()} ${challenge.unit}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // Progress bar (if participating)
              if (isParticipating && userProgress != null) ...[
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.yourProgress,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${(progressPercent * 100).toInt()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progressPercent,
                        backgroundColor: AppTheme.surfaceColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progressPercent >= 1.0 ? Colors.green : AppTheme.primaryColor,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ],

              // Join button (if not participating)
              if (!isParticipating && onJoin != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (onJoin != null) {
                        HapticFeedbackHelper.mediumImpact();
                        onJoin!();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(l10n.joinChallenge),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }

  Color _getChallengeColor(ChallengeType type) {
    switch (type) {
      case ChallengeType.steps:
        return Colors.orange;
      case ChallengeType.sleep:
        return Colors.indigo;
      case ChallengeType.meditation:
        return Colors.purple;
      case ChallengeType.checkIn:
        return Colors.green;
      case ChallengeType.savings:
        return Colors.teal;
      case ChallengeType.hydration:
        return Colors.blue;
      case ChallengeType.custom:
        return AppTheme.primaryColor;
    }
  }

  IconData _getChallengeIcon(ChallengeType type) {
    switch (type) {
      case ChallengeType.steps:
        return Icons.directions_walk;
      case ChallengeType.sleep:
        return Icons.bedtime;
      case ChallengeType.meditation:
        return Icons.self_improvement;
      case ChallengeType.checkIn:
        return Icons.check_circle;
      case ChallengeType.savings:
        return Icons.savings;
      case ChallengeType.hydration:
        return Icons.water_drop;
      case ChallengeType.custom:
        return Icons.emoji_events;
    }
  }
}
