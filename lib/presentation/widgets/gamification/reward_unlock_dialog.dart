import 'package:flutter/material.dart';
import '../../../models/virtual_reward.dart';

/// Dialog que se muestra cuando el usuario desbloquea una recompensa
class RewardUnlockDialog extends StatelessWidget {
  final VirtualReward reward;
  
  const RewardUnlockDialog({
    super.key,
    required this.reward,
  });
  
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icono de recompensa
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _getRarityColor(reward.rarity).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  reward.icon,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Título
            Text(
              '¡Recompensa Desbloqueada!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Nombre de la recompensa
            Text(
              reward.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: _getRarityColor(reward.rarity),
              ),
            ),
            const SizedBox(height: 8),
            // Descripción
            Text(
              reward.description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            // Botón de cerrar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _getRarityColor(reward.rarity),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('¡Genial!'),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getRarityColor(RewardRarity rarity) {
    switch (rarity) {
      case RewardRarity.common:
        return Colors.grey;
      case RewardRarity.rare:
        return Colors.blue;
      case RewardRarity.epic:
        return Colors.purple;
      case RewardRarity.legendary:
        return Colors.orange;
    }
  }
}
