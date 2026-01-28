import 'package:flutter/material.dart';
import '../../../../config/theme.dart';

/// Widget de tarjeta para mostrar un recurso de emergencia.
class EmergencyResourceCard extends StatelessWidget {
  final String title;
  final String number;
  final String description;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onCall;

  const EmergencyResourceCard({
    super.key,
    required this.title,
    required this.number,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            iconColor.withAlpha(26),
            iconColor.withAlpha(13),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: iconColor.withAlpha(77),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: iconColor.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onCall,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _buildIcon(),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildContent(),
                ),
                _buildCallButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: iconColor.withAlpha(38),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        icon,
        color: iconColor,
        size: 28,
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(38),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: iconColor,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCallButton() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withAlpha(38),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.phone,
        color: iconColor,
        size: 24,
      ),
    );
  }
}
