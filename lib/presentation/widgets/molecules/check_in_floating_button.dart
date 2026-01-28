import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';

class CheckInFloatingButton extends ConsumerStatefulWidget {
  const CheckInFloatingButton({super.key});

  @override
  ConsumerState<CheckInFloatingButton> createState() => _CheckInFloatingButtonState();
}

class _CheckInFloatingButtonState extends ConsumerState<CheckInFloatingButton>
    with SingleTickerProviderStateMixin {
  static const String _fabTooltipShownKey = 'fab_tooltip_shown';
  bool _showTooltip = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
    _checkAndShowTooltip();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _checkAndShowTooltip() async {
    final prefs = await SharedPreferences.getInstance();
    final tooltipShown = prefs.getBool(_fabTooltipShownKey) ?? false;
    
    if (!tooltipShown && mounted) {
      setState(() => _showTooltip = true);
      _pulseController.repeat(reverse: true);
      
      // Ocultar tooltip después de 5 segundos
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() => _showTooltip = false);
          _pulseController.stop();
          _pulseController.reset();
          prefs.setBool(_fabTooltipShownKey, true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Responsive(
      mobile: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_showTooltip)
            Positioned(
              bottom: 70,
              right: 0,
              child: _buildTooltip(context, l10n),
            ),
          ScaleTransition(
            scale: _pulseAnimation,
            child: FloatingActionButton.extended(
              heroTag: 'check_in_fab',
              onPressed: () {
                if (_showTooltip) {
                  setState(() => _showTooltip = false);
                  _pulseController.stop();
                  _pulseController.reset();
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool(_fabTooltipShownKey, true);
                  });
                }
                Navigator.pushNamed(context, AppRoutes.checkIn);
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.checkIn),
              backgroundColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
      tablet: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_showTooltip)
            Positioned(
              bottom: 70,
              right: 0,
              child: _buildTooltip(context, l10n),
            ),
          ScaleTransition(
            scale: _pulseAnimation,
            child: FloatingActionButton.extended(
              heroTag: 'check_in_fab',
              onPressed: () {
                if (_showTooltip) {
                  setState(() => _showTooltip = false);
                  _pulseController.stop();
                  _pulseController.reset();
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool(_fabTooltipShownKey, true);
                  });
                }
                Navigator.pushNamed(context, AppRoutes.checkIn);
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.newCheckIn),
              backgroundColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
      desktop: null,
    );
  }

  Widget _buildTooltip(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.info_outline, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Toca aquí para registrar tu estado diario',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              setState(() => _showTooltip = false);
              _pulseController.stop();
              _pulseController.reset();
              SharedPreferences.getInstance().then((prefs) {
                prefs.setBool(_fabTooltipShownKey, true);
              });
            },
            child: const Icon(Icons.close, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}
