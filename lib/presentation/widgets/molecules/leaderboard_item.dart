import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../models/challenge_participant.dart';

class LeaderboardItem extends StatelessWidget {
  final ChallengeParticipant participant;
  final int rank;
  final double targetValue;
  final bool isCurrentUser;

  const LeaderboardItem({
    super.key,
    required this.participant,
    required this.rank,
    required this.targetValue,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final progressPercent = participant.getProgressPercent(targetValue);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppTheme.primaryColor.withValues(alpha: 0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isCurrentUser
            ? Border.all(color: AppTheme.primaryColor, width: 2)
            : Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 36,
            child: _buildRankWidget(),
          ),
          const SizedBox(width: 12),

          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
            backgroundImage: participant.userAvatarUrl != null
                ? NetworkImage(participant.userAvatarUrl!)
                : null,
            child: participant.userAvatarUrl == null
                ? Text(
                    participant.userName.isNotEmpty
                        ? participant.userName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),

          // Name and Progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  participant.userName,
                  style: TextStyle(
                    fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progressPercent,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      participant.isCompleted
                          ? Colors.green
                          : AppTheme.primaryColor,
                    ),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Progress value
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(progressPercent * 100).toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: participant.isCompleted
                      ? Colors.green
                      : AppTheme.textPrimary,
                ),
              ),
              if (participant.isCompleted)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 16,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRankWidget() {
    if (rank == 1) {
      return const Text(
        '🥇',
        style: TextStyle(fontSize: 24),
        textAlign: TextAlign.center,
      );
    } else if (rank == 2) {
      return const Text(
        '🥈',
        style: TextStyle(fontSize: 24),
        textAlign: TextAlign.center,
      );
    } else if (rank == 3) {
      return const Text(
        '🥉',
        style: TextStyle(fontSize: 24),
        textAlign: TextAlign.center,
      );
    } else {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '$rank',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      );
    }
  }
}
