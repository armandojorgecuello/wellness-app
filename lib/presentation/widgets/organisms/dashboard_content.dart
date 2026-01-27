import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../molecules/dashboard_header.dart';
import '../molecules/recommendation_card.dart';
import '../organisms/recent_insights_section.dart';
import '../organisms/goals_summary_section.dart';
import '../organisms/alerts_section.dart';
import '../../providers/alerts_provider.dart';
import '../../pages/routines/routines_page.dart';
import '../../../config/routes.dart';

class DashboardContent extends ConsumerStatefulWidget {
  final String userId;
  final VoidCallback onViewAllInsights;
  final VoidCallback? onViewGoals;
  
  const DashboardContent({
    super.key,
    required this.userId,
    required this.onViewAllInsights,
    this.onViewGoals,
  });

  @override
  ConsumerState<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends ConsumerState<DashboardContent> {
  bool _hasAnalyzed = false;

  @override
  void initState() {
    super.initState();
    // Ejecutar análisis cuando se carga el dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runAnalysis();
    });
  }

  Future<void> _runAnalysis() async {
    if (!_hasAnalyzed) {
      _hasAnalyzed = true;
      final alertsNotifier = ref.read(alertsNotifierProvider.notifier);
      await alertsNotifier.analyzeAndGenerateAlerts(widget.userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.getResponsivePadding();

    return SafeArea(
      child: ResponsiveContainer(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con saludo
              const DashboardHeader(),
              SizedBox(height: spacing * 0.75),
              
              // Sección: Acciones Rápidas
              _buildSection(
                context,
                title: 'Acciones Rápidas',
                icon: Icons.flash_on,
                child: _buildQuickActionsSection(context, spacing),
              ),
              SizedBox(height: spacing * 1.5),
              
              // Sección: Recomendación del Día
              _buildSection(
                context,
                title: AppLocalizations.of(context)!.dailyRecommendation,
                icon: Icons.lightbulb,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const RecommendationCard(),
                ),
              ),
              SizedBox(height: spacing * 1.5),
              
              // Sección: Alertas Importantes
              _buildSection(
                context,
                title: 'Alertas Importantes',
                icon: Icons.notifications_active,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AlertsSection(
                    userId: widget.userId,
                    maxAlerts: 3,
                    showTitle: false, // Ya tenemos título de sección
                  ),
                ),
              ),
              SizedBox(height: spacing * 1.5),
              
              // Sección: Mis Metas
              if (widget.onViewGoals != null) ...[
                _buildSection(
                  context,
                  title: AppLocalizations.of(context)!.myGoals,
                  icon: Icons.track_changes,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GoalsSummarySection(
                      userId: widget.userId,
                      onViewAllPressed: widget.onViewGoals!,
                      showTitle: false, // Ya tenemos título de sección
                    ),
                  ),
                ),
                SizedBox(height: spacing * 1.5),
              ],
              
              // Sección: Insights Recientes
              _buildSection(
                context,
                title: AppLocalizations.of(context)!.recentInsights,
                icon: Icons.insights,
                child: RecentInsightsSection(
                  userId: widget.userId,
                  onViewAllPressed: widget.onViewAllInsights,
                  showTitle: false, // Ya tenemos título de sección
                ),
              ),
              SizedBox(height: spacing * 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título de sección con separador
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Separador visual
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.primaryColor.withValues(alpha: 0.3),
                theme.primaryColor.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Contenido de la sección
        child,
      ],
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, double spacing) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grid de acciones rápidas
          Row(
            children: [
              // Botón de emergencia (más compacto)
              Expanded(
                child: _buildCompactEmergencyButton(context),
              ),
              const SizedBox(width: 12),
              // Acceso rápido a rutinas
              Expanded(
                child: _buildCompactRoutinesButton(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactEmergencyButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.emergency);
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.red.shade500,
                        Colors.red.shade600,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.emergency,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.emergencyMode,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactRoutinesButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RoutinesPage()),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fitness_center,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.routines,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
