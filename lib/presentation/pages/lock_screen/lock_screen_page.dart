import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/lock_screen_widget.dart';
import '../../../config/routes.dart';
import '../../../config/theme.dart';

/// Pantalla de bloqueo con botón de emergencia.
///
/// Esta pantalla está diseñada para funcionar como una pantalla de bloqueo
/// con acceso rápido a llamadas de emergencia. Funciona tanto en iOS como Android.
class LockScreenPage extends StatefulWidget {
  /// Número de emergencia a llamar. Si es null, usa el número por defecto.
  final String? emergencyNumber;

  /// Código de país para determinar el número de emergencia por defecto.
  final String? countryCode;

  const LockScreenPage({
    super.key,
    this.emergencyNumber,
    this.countryCode,
  });

  @override
  State<LockScreenPage> createState() => _LockScreenPageState();
}

class _LockScreenPageState extends State<LockScreenPage> {
  double _dragOffset = 0.0;
  bool _isUnlocking = false;

  @override
  void initState() {
    super.initState();
    // Ocultar barra de estado para una experiencia más inmersiva
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // Restaurar barra de estado
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _handleUnlock() {
    if (_isUnlocking) return;

    setState(() {
      _isUnlocking = true;
    });

    // Feedback háptico
    HapticFeedback.lightImpact();

    // Navegar a la pantalla principal después de un breve delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          // Permitir desbloquear deslizando hacia arriba
          if (details.delta.dy < 0) {
            setState(() {
              _dragOffset += details.delta.dy.abs();
            });
          } else {
            setState(() {
              _dragOffset = (_dragOffset - details.delta.dy).clamp(0.0, 200.0);
            });
          }
        },
        onVerticalDragEnd: (details) {
          // Si se deslizó lo suficiente, desbloquear
          if (_dragOffset > 100) {
            _handleUnlock();
          } else {
            setState(() {
              _dragOffset = 0.0;
            });
          }
        },
        child: Stack(
          children: [
            // Widget de pantalla de bloqueo
            LockScreenWidget(
              emergencyNumber: widget.emergencyNumber,
              countryCode: widget.countryCode,
              showInfo: true,
            ),

            // Indicador de deslizar (se muestra cuando se desliza)
            if (_dragOffset > 0)
              Positioned(
                bottom: 40 + _dragOffset.clamp(0.0, 100.0),
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: (_dragOffset / 100).clamp(0.0, 1.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.arrow_upward,
                        color: AppTheme.primaryColor,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Desliza para desbloquear',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Botón de desbloquear en la esquina superior
            Positioned(
              top: 20,
              right: 20,
              child: SafeArea(
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.lock_open,
                      color: AppTheme.primaryColor,
                      size: 24,
                    ),
                  ),
                  onPressed: _handleUnlock,
                  tooltip: 'Desbloquear',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
