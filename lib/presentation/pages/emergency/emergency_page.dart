import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../models/emergency_contact.dart';
import '../../../services/emergency_numbers_api_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/emergency_service.dart';
import '../../../utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
// Widgets extraídos disponibles en: widgets/emergency_widgets.dart

// ╔══════════════════════════════════════════════════════════════════════════════╗
// ║                    DOCUMENTACIÓN: PANTALLA DE EMERGENCIA (UI)                ║
// ╠══════════════════════════════════════════════════════════════════════════════╣
// ║                                                                              ║
// ║  DESCRIPCIÓN                                                                 ║
// ║  ───────────                                                                 ║
// ║  Esta pantalla permite al usuario:                                           ║
// ║  • Llamar a números de emergencia con UN SOLO TOQUE                          ║
// ║  • Enviar SMS automático a contactos de emergencia con ubicación GPS         ║
// ║  • Gestionar contactos de emergencia (agregar, editar, eliminar)             ║
// ║  • Configurar un número de emergencia personalizado                          ║
// ║                                                                              ║
// ║  FLUJO DE USO                                                                ║
// ║  ────────────                                                                ║
// ║                                                                              ║
// ║  1. Usuario entra a la pantalla                                              ║
// ║     └─ initState() solicita permisos proactivamente                          ║
// ║        (llamadas, SMS, ubicación)                                            ║
// ║                                                                              ║
// ║  2. Usuario presiona botón de emergencia principal                           ║
// ║     └─ _callEmergencyNumber() ejecuta:                                       ║
// ║        • Llamada DIRECTA al número (sin abrir app teléfono)                  ║
// ║        • SMS automático al contacto primario con ubicación                   ║
// ║                                                                              ║
// ║  3. Usuario presiona un contacto de emergencia                               ║
// ║     └─ _callEmergencyContact() ejecuta:                                      ║
// ║        • Llamada DIRECTA al contacto (sin abrir app teléfono)                ║
// ║                                                                              ║
// ║  MÉTODOS PRINCIPALES                                                         ║
// ║  ───────────────────                                                         ║
// ║                                                                              ║
// ║  ┌────────────────────────────┬──────────────────────────────────────────┐  ║
// ║  │ Método                     │ Descripción                              │  ║
// ║  ├────────────────────────────┼──────────────────────────────────────────┤  ║
// ║  │ _requestPermissionsOnInit  │ Solicita permisos al iniciar pantalla    │  ║
// ║  │ _callEmergencyNumber       │ Llamada + SMS (acción completa)          │  ║
// ║  │ _callEmergencyContact      │ Solo llamada a un contacto               │  ║
// ║  │ _loadEmergencyContacts     │ Carga contactos de Firestore             │  ║
// ║  │ _loadEmergencyNumbers      │ Carga números de API externa             │  ║
// ║  └────────────────────────────┴──────────────────────────────────────────┘  ║
// ║                                                                              ║
// ║  COMUNICACIÓN CON EmergencyService                                          ║
// ║  ─────────────────────────────────                                          ║
// ║                                                                              ║
// ║  EmergencyPage                    EmergencyService                          ║
// ║  ─────────────                    ────────────────                          ║
// ║                                                                              ║
// ║  initState()                                                                ║
// ║      │                                                                      ║
// ║      └─► requestAllPermissions()  ──► Solicita permisos al SO               ║
// ║                                                                              ║
// ║  _callEmergencyNumber()                                                     ║
// ║      │                                                                      ║
// ║      └─► triggerEmergencyAction() ──► Llamada + SMS + GPS                   ║
// ║              │                                                              ║
// ║              └─► EmergencyActionResult (estado de cada acción)              ║
// ║                                                                              ║
// ║  _callEmergencyContact()                                                    ║
// ║      │                                                                      ║
// ║      └─► makeEmergencyCall()      ──► Solo llamada directa                  ║
// ║                                                                              ║
// ║  MANEJO DE RESULTADOS                                                       ║
// ║  ────────────────────                                                       ║
// ║                                                                              ║
// ║  El método _callEmergencyNumber() maneja 3 escenarios:                      ║
// ║                                                                              ║
// ║  1. result.allSucceeded  → SnackBar verde: "Todo funcionó"                  ║
// ║  2. result.anySucceeded  → SnackBar naranja: detalles de qué funcionó       ║
// ║  3. !result.anySucceeded → SnackBar rojo: errores específicos               ║
// ║                                                                              ║
// ║  ARCHIVOS RELACIONADOS                                                      ║
// ║  ─────────────────────                                                      ║
// ║                                                                              ║
// ║  • lib/services/emergency_service.dart  → Lógica de negocio                 ║
// ║  • android/.../MainActivity.kt          → Código nativo Android             ║
// ║  • ios/Runner/AppDelegate.swift         → Código nativo iOS                 ║
// ║  • android/app/src/main/AndroidManifest.xml → Permisos declarados           ║
// ║                                                                              ║
// ╚══════════════════════════════════════════════════════════════════════════════╝

/// Pantalla de emergencia que permite realizar llamadas directas y enviar SMS.
///
/// Al entrar a esta pantalla, se solicitan automáticamente los permisos
/// necesarios (llamadas, SMS, ubicación) para que estén disponibles cuando
/// el usuario los necesite en una emergencia real.
class EmergencyPage extends ConsumerStatefulWidget {
  const EmergencyPage({super.key});

  @override
  ConsumerState<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends ConsumerState<EmergencyPage> {
  final AuthService _authService = AuthService();
  final EmergencyService _emergencyService = EmergencyService();
  bool _isLoadingNumbers = false;
  bool _hasLoadedNumbers = false; // Flag para evitar cargar múltiples veces
  List<EmergencyContact> _contacts = [];
  Map<String, dynamic>? _emergencyNumbers;
  String? _customEmergencyNumber;

  @override
  void initState() {
    super.initState();
    _loadEmergencyContacts();
    _loadCustomEmergencyNumber();
    _requestPermissionsOnInit();
  }

  /// Solicita permisos necesarios al iniciar la pantalla
  Future<void> _requestPermissionsOnInit() async {
    // Solicitar permisos de forma proactiva para evitar fallos en emergencias
    await _emergencyService.requestAllPermissions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cargar números de emergencia aquí porque necesitamos acceso a Localizations
    // Solo cargar una vez
    if (!_hasLoadedNumbers) {
      _hasLoadedNumbers = true;
      _loadEmergencyNumbers();
    }
  }

  Future<void> _loadEmergencyNumbers() async {
    setState(() {
      _isLoadingNumbers = true;
    });

    try {
      final countryCode = _getCountryCode();
      // Llamar a la API real de emergencynumberapi.com
      final numbers = await EmergencyNumbersApiService.getEmergencyNumbersForCountry(countryCode);
      
      if (mounted) {
        setState(() {
          _emergencyNumbers = numbers;
          _isLoadingNumbers = false;
        });
        // Debug: imprimir números cargados
        print('Números de emergencia cargados: $numbers');
      }
    } catch (e, stackTrace) {
      print('Error cargando números de emergencia: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isLoadingNumbers = false;
        });
      }
    }
  }

  Future<void> _loadCustomEmergencyNumber() async {
    final authState = ref.read(authNotifierProvider);
    final authData = authState.valueOrNull;
    if (authData?.user == null) return;

    final userData = await _authService.getUserData(authData!.user!.uid);
    
    if (mounted && userData != null) {
      setState(() {
        _customEmergencyNumber = userData.customEmergencyNumber;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadEmergencyContacts() async {
    final authState = ref.read(authNotifierProvider);
    final authData = authState.valueOrNull;
    if (authData?.user == null) return;

    final dataNotifier = ref.read(dataNotifierProvider.notifier);
    final contacts = await dataNotifier.getEmergencyContacts(authData!.user!.uid);
    
    if (mounted) {
      setState(() {
        _contacts = contacts;
      });
    }
  }


  Future<void> _callEmergencyContact(EmergencyContact contact) async {
    try {
      // Usar el servicio nativo para llamar directamente
      await _emergencyService.makeEmergencyCall(
        emergencyNumber: contact.phoneNumber,
      );
    } on EmergencyException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(e.userFriendlyMessage),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(AppLocalizations.of(context)!.errorCallingContact),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  /// Llama al número de emergencia y envía SMS al contacto de emergencia
  /// con una sola acción
  Future<void> _callEmergencyNumber(String number) async {
    try {
      final countryCode = _getCountryCode();
      final result = await _emergencyService.triggerEmergencyAction(
        emergencyNumber: number,
        countryCode: countryCode,
      );

      if (!mounted) return;

      // Mostrar feedback según el resultado
      if (result.allSucceeded) {
        // Todo funcionó correctamente
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.emergencyActionTriggered,
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 3),
          ),
        );
      } else if (result.anySucceeded) {
        // Funcionó parcialmente - mostrar detalles
        final List<String> messages = [];
        if (result.callSucceeded) {
          messages.add('✓ Llamada iniciada');
        } else if (result.callError != null) {
          messages.add('✗ Llamada: ${result.callError}');
        }
        if (result.smsSucceeded) {
          messages.add('✓ SMS enviado');
        } else if (result.smsError != null) {
          messages.add('✗ SMS: ${result.smsError}');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Acción parcialmente completada',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...messages.map((msg) => Padding(
                      padding: const EdgeInsets.only(left: 36),
                      child: Text(msg, style: const TextStyle(fontSize: 13)),
                    )),
              ],
            ),
            backgroundColor: Colors.orange.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 5),
          ),
        );
      } else {
        // Nada funcionó
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.emergencyActionError,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                if (result.callError != null) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 36),
                    child: Text(
                      'Llamada: ${result.callError}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
                if (result.smsError != null) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 36),
                    child: Text(
                      'SMS: ${result.smsError}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } on EmergencyException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(e.userFriendlyMessage),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.emergencyActionError,
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  String _getCountryCode() {
    // Obtener el código de país del locale actual
    final locale = Localizations.localeOf(context);
    return locale.countryCode ?? 'CO'; // Default a CO (Colombia) si no se puede determinar
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = context.getResponsivePadding();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Usar número personalizado si existe, sino usar el de la API
    final emergencyNumber = _customEmergencyNumber ?? 
                           (_emergencyNumbers?['police'] as String? ?? '123');
    final emergencyNumbers = _emergencyNumbers ?? {};

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha:0.1),
                width: 1,
              ),
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.red.shade500,
                    Colors.red.shade700,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withValues(alpha:0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: const Icon(
                Icons.emergency,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.emergencyMode,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Estamos aquí para ayudarte',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    Colors.red.shade900.withValues(alpha:0.08),
                    Theme.of(context).scaffoldBackgroundColor,
                  ]
                : [
                    Colors.red.shade50.withValues(alpha:0.4),
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: spacing, vertical: spacing * 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Botón de emergencia principal
                if (_isLoadingNumbers)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 32),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else
                  _buildEmergencyButton(context, l10n, emergencyNumber, _customEmergencyNumber != null),
                SizedBox(height: spacing * 1.5),
                
                // Configurar número personalizado
                _buildCustomNumberSection(context, l10n),
                SizedBox(height: spacing * 1.5),
                
                // Recursos de emergencia
                if (!_isLoadingNumbers)
                  _buildEmergencyResources(context, l10n, emergencyNumbers),
                SizedBox(height: spacing * 1.5),
                
                // Contactos de emergencia
                _buildEmergencyContacts(context, l10n),
                SizedBox(height: spacing * 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyButton(
    BuildContext context,
    AppLocalizations l10n,
    String emergencyNumber,
    bool isCustom,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.red.withValues(alpha:0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha:0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _callEmergencyNumber(emergencyNumber),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icono más pequeño y elegante
                Container(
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
                        color: Colors.red.withValues(alpha:0.25),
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
                ),
                const SizedBox(width: 16),
                // Contenido principal
                Expanded(
                  child: Column(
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
                                color: Theme.of(context).textTheme.titleLarge?.color,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          if (isCustom)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha:0.15),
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
                            ),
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
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Botón de llamada más discreto
                Container(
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
                        color: Colors.red.withValues(alpha:0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _callEmergencyNumber(emergencyNumber),
                      borderRadius: BorderRadius.circular(14),
                      child: const Icon(
                        Icons.phone,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomNumberSection(BuildContext context, AppLocalizations l10n) {
    return _buildSectionCard(
      context: context,
      title: l10n.customEmergencyNumber,
      icon: Icons.settings,
      iconColor: AppTheme.primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.customEmergencyNumberDescription,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          if (_customEmergencyNumber != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentColor.withValues(alpha:0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: AppTheme.accentColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.configuredNumber,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _customEmergencyNumber!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showCustomNumberDialog(context),
                    color: AppTheme.primaryColor,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeCustomNumber(context),
                    color: Colors.red,
                  ),
                ],
              ),
            ),
          ] else ...[
            ElevatedButton.icon(
              onPressed: () => _showCustomNumberDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addCustomNumber),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showCustomNumberDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final numberController = TextEditingController(text: _customEmergencyNumber ?? '');
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha:0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.phone,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.customEmergencyNumber,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.enterCustomEmergencyNumber,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: numberController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.customNumberLabel,
                hintText: l10n.customNumberHint,
                prefixIcon: const Icon(Icons.phone),
                filled: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final number = numberController.text.trim();
              if (number.isNotEmpty) {
                final authState = ref.read(authNotifierProvider);
                final authData = authState.valueOrNull;
                if (authData?.user != null) {
                  await _authService.updateCustomEmergencyNumber(number);
                  
                  if (mounted) {
                    Navigator.pop(dialogContext);
                    _loadCustomEmergencyNumber();
                    // Recargar números para actualizar el botón
                    setState(() {});
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _removeCustomNumber(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.removeCustomNumber),
        content: Text(
          l10n.removeCustomNumberConfirmation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(AppLocalizations.of(context)!.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authState = ref.read(authNotifierProvider);
      final authData = authState.valueOrNull;
      if (authData?.user != null) {
        await _authService.updateCustomEmergencyNumber(null);
        
        if (mounted) {
          _loadCustomEmergencyNumber();
          setState(() {});
        }
      }
    }
  }

  Widget _buildEmergencyResources(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> emergencyNumbers,
  ) {
    final resources = <Map<String, dynamic>>[];
    
    // Agregar número de policía si está disponible
    final policeNumber = emergencyNumbers['police'] as String?;
    if (policeNumber != null && policeNumber.isNotEmpty) {
      resources.add({
        'title': 'Policía',
        'number': policeNumber,
        'description': 'Número de emergencia para la policía',
        'icon': Icons.local_police,
        'color': Colors.blue,
      });
    }
    
    // Agregar número médico/ambulancia si está disponible
    final medicalNumber = emergencyNumbers['medical'] as String?;
    if (medicalNumber != null && medicalNumber.isNotEmpty) {
      resources.add({
        'title': 'Ambulancia / Emergencias Médicas',
        'number': medicalNumber,
        'description': 'Número de emergencia para servicios médicos',
        'icon': Icons.medical_services,
        'color': Colors.red,
      });
    }
    
    // Agregar número de bomberos si está disponible
    final fireNumber = emergencyNumbers['fire'] as String?;
    if (fireNumber != null && fireNumber.isNotEmpty) {
      resources.add({
        'title': 'Bomberos',
        'number': fireNumber,
        'description': 'Número de emergencia para bomberos',
        'icon': Icons.fire_extinguisher,
        'color': Colors.orange,
      });
    }
    
    // Agregar número de prevención de suicidio si está disponible
    final suicideNumber = emergencyNumbers['suicide_prevention'] as String?;
    if (suicideNumber != null && suicideNumber.isNotEmpty) {
      resources.add({
        'title': l10n.nationalSuicidePrevention,
        'number': suicideNumber,
        'description': l10n.nationalSuicidePreventionDescription,
        'icon': Icons.favorite,
        'color': Colors.pink,
      });
    }
    
    // Agregar línea de texto de crisis si está disponible
    final crisisTextNumber = emergencyNumbers['crisis_text'] as String?;
    if (crisisTextNumber != null && crisisTextNumber.isNotEmpty) {
      resources.add({
        'title': l10n.crisisTextLine,
        'number': crisisTextNumber,
        'description': l10n.crisisTextLineDescription,
        'icon': Icons.message,
        'color': Colors.blue,
      });
    }
    
    // Agregar línea de salud mental si está disponible
    final mentalHealthNumber = emergencyNumbers['mental_health'] as String?;
    if (mentalHealthNumber != null && mentalHealthNumber.isNotEmpty) {
      resources.add({
        'title': l10n.mentalHealthHotline,
        'number': mentalHealthNumber,
        'description': l10n.mentalHealthHotlineDescription,
        'icon': Icons.health_and_safety,
        'color': Colors.green,
      });
    }
    
    // Si no hay recursos específicos, mostrar mensaje
    if (resources.isEmpty) {
      return _buildSectionCard(
        context: context,
        title: l10n.emergencyResources,
        icon: Icons.info_outline,
        iconColor: AppTheme.primaryColor,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 48,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Los números de emergencia específicos para ${emergencyNumbers['name'] ?? 'tu país'} se mostrarán aquí cuando estén disponibles.',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildSectionCard(
      context: context,
      title: l10n.emergencyResources,
      icon: Icons.info_outline,
      iconColor: AppTheme.primaryColor,
      child: Column(
        children: resources.asMap().entries.map((entry) {
          final index = entry.key;
          final resource = entry.value;
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 300 + (index * 100)),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: _buildResourceCard(
              context,
              resource['title'] as String,
              resource['number'] as String,
              resource['description'] as String,
              resource['icon'] as IconData,
              resource['color'] as Color,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildResourceCard(
    BuildContext context,
    String title,
    String number,
    String description,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            iconColor.withValues(alpha:0.1),
            iconColor.withValues(alpha:0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: iconColor.withValues(alpha:0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha:0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _callEmergencyNumber(number),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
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
                          color: iconColor.withValues(alpha:0.15),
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
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha:0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.phone,
                    color: iconColor,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts(BuildContext context, AppLocalizations l10n) {
    return _buildSectionCard(
      context: context,
      title: l10n.emergencyContacts,
      icon: Icons.contacts,
      iconColor: AppTheme.primaryColor,
      action: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.add,
            color: AppTheme.primaryColor,
            size: 24,
          ),
        ),
        onPressed: () => _showAddContactDialog(context),
        tooltip: l10n.addContact,
      ),
      child: _contacts.isEmpty
          ? Container(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha:0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.contact_phone_outlined,
                      size: 56,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.noEmergencyContacts,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addFirstContact),
                    onPressed: () => _showAddContactDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: _contacts.asMap().entries.map((entry) {
                final index = entry.key;
                final contact = entry.value;
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: _buildContactCard(context, contact),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildContactCard(BuildContext context, EmergencyContact contact) {
    final isPrimary = contact.isPrimary;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: isPrimary
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor.withValues(alpha:0.15),
                  AppTheme.primaryColor.withValues(alpha:0.08),
                ],
              )
            : null,
        color: isPrimary ? null : AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPrimary
              ? AppTheme.primaryColor
              : AppTheme.primaryColor.withValues(alpha:0.2),
          width: isPrimary ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isPrimary ? AppTheme.primaryColor : Colors.grey)
                .withValues(alpha:0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _callEmergencyContact(contact),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primaryColor,
                        AppTheme.secondaryColor,
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha:0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      contact.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              contact.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (isPrimary)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppTheme.primaryColor,
                                    AppTheme.secondaryColor,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.primary,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (contact.relationship != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.people_outline,
                              size: 14,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              contact.relationship!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            contact.phoneNumber,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha:0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.phone,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton(
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppTheme.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.edit, color: AppTheme.primaryColor, size: 20),
                          const SizedBox(width: 12),
                          Text(AppLocalizations.of(context)!.edit),
                        ],
                      ),
                      onTap: () => Future.delayed(
                        const Duration(milliseconds: 100),
                        () => _showEditContactDialog(context, contact),
                      ),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.delete, color: Colors.red, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            AppLocalizations.of(context)!.delete,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                      onTap: () => Future.delayed(
                        const Duration(milliseconds: 100),
                        () => _showDeleteContactDialog(context, contact),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
    Widget? action,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                if (action != null) action,
              ],
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final relationshipController = TextEditingController();
    bool isPrimary = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha:0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_add,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.addEmergencyContact,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.name,
                  hintText: AppLocalizations.of(context)!.contactNameHint,
                  prefixIcon: const Icon(Icons.person),
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.phoneNumber,
                  hintText: '+1234567890',
                  prefixIcon: const Icon(Icons.phone),
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: relationshipController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.relationship,
                  hintText: AppLocalizations.of(context)!.relationshipHint,
                  prefixIcon: const Icon(Icons.people),
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CheckboxListTile(
                  title: Text(AppLocalizations.of(context)!.setAsPrimary),
                  value: isPrimary,
                  onChanged: (value) => setState(() => isPrimary = value ?? false),
                  activeColor: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isNotEmpty &&
                        phoneController.text.isNotEmpty) {
                      final authState = ref.read(authNotifierProvider);
                      final authData = authState.valueOrNull;
                      if (authData?.user != null) {
                        final contact = EmergencyContact(
                          name: nameController.text,
                          phoneNumber: phoneController.text,
                          relationship: relationshipController.text.isEmpty
                              ? null
                              : relationshipController.text,
                          isPrimary: isPrimary,
                        );

                        final dataNotifier = ref.read(dataNotifierProvider.notifier);
                        await dataNotifier.addEmergencyContact(
                          authData!.user!.uid,
                          contact,
                        );

                        if (mounted) {
                          Navigator.pop(dialogContext);
                          _loadEmergencyContacts();
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.save,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditContactDialog(BuildContext context, EmergencyContact contact) {
    final nameController = TextEditingController(text: contact.name);
    final phoneController = TextEditingController(text: contact.phoneNumber);
    final relationshipController =
        TextEditingController(text: contact.relationship ?? '');
    bool isPrimary = contact.isPrimary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha:0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.editEmergencyContact,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.name,
                  prefixIcon: const Icon(Icons.person),
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.phoneNumber,
                  prefixIcon: const Icon(Icons.phone),
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: relationshipController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.relationship,
                  prefixIcon: const Icon(Icons.people),
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CheckboxListTile(
                  title: Text(AppLocalizations.of(context)!.setAsPrimary),
                  value: isPrimary,
                  onChanged: (value) => setState(() => isPrimary = value ?? false),
                  activeColor: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isNotEmpty &&
                        phoneController.text.isNotEmpty) {
                      final authState = ref.read(authNotifierProvider);
                      final authData = authState.valueOrNull;
                      if (authData?.user != null && contact.id != null) {
                        final updatedContact = contact.copyWith(
                          name: nameController.text,
                          phoneNumber: phoneController.text,
                          relationship: relationshipController.text.isEmpty
                              ? null
                              : relationshipController.text,
                          isPrimary: isPrimary,
                        );

                        final dataNotifier = ref.read(dataNotifierProvider.notifier);
                        await dataNotifier.updateEmergencyContact(
                          authData!.user!.uid,
                          contact.id!,
                          updatedContact,
                        );

                        if (mounted) {
                          Navigator.pop(dialogContext);
                          _loadEmergencyContacts();
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.save,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteContactDialog(BuildContext context, EmergencyContact contact) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha:0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.deleteEmergencyContact,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
        content: Text(
          AppLocalizations.of(context)!.deleteEmergencyContactConfirmation,
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final authState = ref.read(authNotifierProvider);
              final authData = authState.valueOrNull;
              if (authData?.user != null && contact.id != null) {
                final dataNotifier = ref.read(dataNotifierProvider.notifier);
                await dataNotifier.deleteEmergencyContact(
                  authData!.user!.uid,
                  contact.id!,
                );

                if (mounted) {
                  Navigator.pop(dialogContext);
                  _loadEmergencyContacts();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(AppLocalizations.of(context)!.delete),
          ),
        ],
      ),
    );
  }
}
