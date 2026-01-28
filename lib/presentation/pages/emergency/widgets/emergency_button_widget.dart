import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

/// Widget del botón principal de emergencia.
/// Permite realizar llamadas de emergencia con un solo toque.
class EmergencyButtonWidget extends StatelessWidget {
  final String emergencyNumber;
  final bool isCustomNumber;
  final VoidCallback onPressed;

  const EmergencyButtonWidget({
    super.key,
    required this.emergencyNumber,
    required this.isCustomNumber,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.red.withAlpha(51),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(20),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _buildEmergencyIcon(),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildContent(context, l10n, theme),
                ),
                const SizedBox(width: 12),
                _buildCallButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyIcon() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.shade500,
            Colors.red.shade600,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(64),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.emergency,
        color: Colors.white,
        size: 28,
      ),
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.emergencyButton,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.titleLarge?.color,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (isCustomNumber) _buildCustomBadge(l10n),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          emergencyNumber,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.red.shade600,
            letterSpacing: 1.5,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.emergencyButtonDescription,
          style: TextStyle(
            fontSize: 12,
            color: theme.textTheme.bodySmall?.color,
            height: 1.3,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildCustomBadge(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.withAlpha(38),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star,
            size: 12,
            color: Colors.amber.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            l10n.personalizedNumber,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.amber.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallButton() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.shade500,
            Colors.red.shade600,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(77),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: const Icon(
            Icons.phone,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}
