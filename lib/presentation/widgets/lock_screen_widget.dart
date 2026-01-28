import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../services/emergency_service.dart';
import '../../config/theme.dart';

/// Widget de pantalla de bloqueo con botón de emergencia.
///
/// Este widget está diseñado para ser usado como pantalla de bloqueo
/// con un botón de emergencia grande y fácil de presionar.
/// Funciona tanto en iOS como en Android.
class LockScreenWidget extends StatefulWidget {
  /// Número de emergencia a llamar. Si es null, usa el número por defecto.
  final String? emergencyNumber;

  /// Código de país para determinar el número de emergencia por defecto.
  final String? countryCode;

  /// Callback opcional cuando se presiona el botón de emergencia.
  final VoidCallback? onEmergencyPressed;

  /// Muestra información adicional debajo del botón.
  final bool showInfo;

  const LockScreenWidget({
    super.key,
    this.emergencyNumber,
    this.countryCode,
    this.onEmergencyPressed,
    this.showInfo = true,
  });

  @override
  State<LockScreenWidget> createState() => _LockScreenWidgetState();
}

class _LockScreenWidgetState extends State<LockScreenWidget>
    with SingleTickerProviderStateMixin {
  final EmergencyService _emergencyService = EmergencyService();
  bool _isCalling = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Animación de pulso para el botón de emergencia
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Solicitar permisos al iniciar
    _requestPermissions();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    try {
      await _emergencyService.requestAllPermissions();
    } catch (e) {
      // Silenciar errores de permisos en la pantalla de bloqueo
      debugPrint('Error solicitando permisos: $e');
    }
  }

  Future<void> _handleEmergencyCall() async {
    if (_isCalling) return;

    setState(() {
      _isCalling = true;
    });

    // Feedback háptico
    HapticFeedback.mediumImpact();

    // Ejecutar callback si existe
    widget.onEmergencyPressed?.call();

    try {
      // Obtener el código de país del locale si no se proporcionó
      final countryCode = widget.countryCode ??
          (Localizations.localeOf(context).countryCode ?? 'CO');

      // Realizar llamada de emergencia
      await _emergencyService.makeEmergencyCall(
        emergencyNumber: widget.emergencyNumber,
        countryCode: countryCode,
      );
    } catch (e) {
      // Mostrar error si es necesario
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().contains('PERMISSION')
                  ? AppLocalizations.of(context)?.emergencyActionError ??
                      'Se requiere permiso para realizar llamadas'
                  : AppLocalizations.of(context)?.emergencyActionError ??
                      'Error al realizar la llamada',
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCalling = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final emergencyNumber = widget.emergencyNumber ?? '123';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  Colors.red.shade900.withValues(alpha: 0.1),
                  Theme.of(context).scaffoldBackgroundColor,
                ]
              : [
                  Colors.red.shade50.withValues(alpha: 0.3),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo o icono de la app (opcional)
            if (widget.showInfo) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.health_and_safety,
                  size: 48,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 40),
            ],

            // Botón de emergencia principal
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isCalling ? 0.95 : _pulseAnimation.value,
                  child: GestureDetector(
                    onTap: _isCalling ? null : _handleEmergencyCall,
                    child: Container(
                      width: size.width * 0.7,
                      height: size.width * 0.7,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.red.shade600,
                            Colors.red.shade800,
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 10,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: _isCalling
                          ? const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                strokeWidth: 4,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.emergency,
                                  color: Colors.white,
                                  size: 64,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n?.emergencyButton ?? 'EMERGENCIA',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  emergencyNumber,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),

            // Información adicional
            if (widget.showInfo) ...[
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  l10n?.emergencyButtonDescription ??
                      'Presiona para llamar a emergencias',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    height: 1.5,
                  ),
                ),
              ),
            ],

            // Indicador de deslizar para desbloquear (opcional)
            if (widget.showInfo) ...[
              const SizedBox(height: 60),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.swipe_up,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Desliza para desbloquear',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
