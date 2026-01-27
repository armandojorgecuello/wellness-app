import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../models/exercise.dart';

class ExerciseStepWidget extends StatefulWidget {
  final Exercise exercise;
  final int remainingSeconds;
  final bool isPaused;

  const ExerciseStepWidget({
    super.key,
    required this.exercise,
    required this.remainingSeconds,
    required this.isPaused,
  });

  @override
  State<ExerciseStepWidget> createState() => _ExerciseStepWidgetState();
}

class _ExerciseStepWidgetState extends State<ExerciseStepWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    if (widget.exercise.type == ExerciseType.breathing && !widget.isPaused) {
      _startBreathingAnimation();
    }
  }

  @override
  void didUpdateWidget(ExerciseStepWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.exercise.type == ExerciseType.breathing) {
      if (widget.isPaused) {
        _animationController.stop();
      } else {
        _startBreathingAnimation();
      }
    }
  }

  void _startBreathingAnimation() {
    if (widget.exercise.type != ExerciseType.breathing) return;
    
    final breathingIn = widget.exercise.breathingInSeconds ?? 4;
    final breathingOut = widget.exercise.breathingOutSeconds ?? 4;
    final hold = widget.exercise.holdSeconds ?? 0;
    final holdAfterExhale = widget.exercise.config?['hold_after_exhale'] as int? ?? 0;
    
    final totalCycle = breathingIn + hold + breathingOut + holdAfterExhale;
    final elapsed = widget.exercise.durationSeconds - widget.remainingSeconds;
    final cyclePosition = elapsed % totalCycle;
    
    Duration animationDuration;
    
    if (cyclePosition < breathingIn) {
      // Inhalar
      final remainingInPhase = breathingIn - cyclePosition;
      animationDuration = Duration(seconds: remainingInPhase);
      _animationController.repeat(reverse: false);
    } else if (cyclePosition < breathingIn + hold) {
      // Mantener (después de inhalar)
      final remainingInPhase = (breathingIn + hold) - cyclePosition;
      animationDuration = Duration(seconds: remainingInPhase);
      _animationController.stop();
      _animationController.value = 1.0; // Mantener expandido
    } else if (cyclePosition < breathingIn + hold + breathingOut) {
      // Exhalar
      final remainingInPhase = (breathingIn + hold + breathingOut) - cyclePosition;
      animationDuration = Duration(seconds: remainingInPhase);
      _animationController.repeat(reverse: true);
    } else {
      // Mantener (después de exhalar)
      final remainingInPhase = totalCycle - cyclePosition;
      animationDuration = Duration(seconds: remainingInPhase);
      _animationController.stop();
      _animationController.value = 0.8; // Mantener contraído
    }
    
    _animationController.duration = animationDuration;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Title
        Text(
          widget.exercise.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppConstants.paddingL),
        
        // Timer or breathing indicator
        if (widget.exercise.type == ExerciseType.breathing)
          _buildBreathingIndicator(context)
        else
          _buildTimer(context),
        
        const SizedBox(height: AppConstants.paddingXL),
        
        // Description
        if (widget.exercise.description != null) ...[
          Text(
            widget.exercise.description!,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.paddingL),
        ],
        
        // Instructions
        if (widget.exercise.instructions != null && widget.exercise.instructions!.isNotEmpty) ...[
          ...widget.exercise.instructions!.map((instruction) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_right,
                      size: 20,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: AppConstants.paddingS),
                    Expanded(
                      child: Text(
                        instruction,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )),
        ],
        
        // Pause indicator
        if (widget.isPaused) ...[
          const SizedBox(height: AppConstants.paddingL),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingS,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.pause,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: AppConstants.paddingS),
                Text(
                  'Pausado',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTimer(BuildContext context) {
    final minutes = widget.remainingSeconds ~/ 60;
    final seconds = widget.remainingSeconds % 60;
    
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        border: Border.all(
          color: Theme.of(context).primaryColor,
          width: 4,
        ),
      ),
      child: Center(
        child: Text(
          '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        ),
      ),
    );
  }

  Widget _buildBreathingIndicator(BuildContext context) {
    final breathingIn = widget.exercise.breathingInSeconds ?? 4;
    final breathingOut = widget.exercise.breathingOutSeconds ?? 4;
    final hold = widget.exercise.holdSeconds ?? 0;
    final holdAfterExhale = widget.exercise.config?['hold_after_exhale'] as int? ?? 0;
    
    // Calcular fase actual del ciclo
    final totalCycle = breathingIn + hold + breathingOut + holdAfterExhale;
    final elapsed = widget.exercise.durationSeconds - widget.remainingSeconds;
    final cyclePosition = elapsed % totalCycle;
    
    String phase;
    int secondsInPhase;
    Color phaseColor;
    IconData phaseIcon;
    
    if (cyclePosition < breathingIn) {
      phase = 'Inhalar';
      secondsInPhase = breathingIn - cyclePosition;
      phaseColor = Colors.green;
      phaseIcon = Icons.arrow_downward;
    } else if (cyclePosition < breathingIn + hold) {
      phase = 'Mantener';
      secondsInPhase = (breathingIn + hold) - cyclePosition;
      phaseColor = Colors.blue;
      phaseIcon = Icons.pause;
    } else if (cyclePosition < breathingIn + hold + breathingOut) {
      phase = 'Exhalar';
      secondsInPhase = (breathingIn + hold + breathingOut) - cyclePosition;
      phaseColor = Colors.orange;
      phaseIcon = Icons.arrow_upward;
    } else {
      phase = 'Mantener';
      secondsInPhase = totalCycle - cyclePosition;
      phaseColor = Colors.purple;
      phaseIcon = Icons.pause;
    }
    
    final cycles = widget.exercise.config?['cycles'] as int? ?? 1;
    final currentCycle = (elapsed ~/ totalCycle) + 1;
    
    return Column(
      children: [
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: widget.isPaused ? 1.0 : _scaleAnimation.value,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: phaseColor.withValues(alpha: 0.2),
                  border: Border.all(
                    color: phaseColor,
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        phaseIcon,
                        size: 64,
                        color: phaseColor,
                      ),
                      const SizedBox(height: AppConstants.paddingS),
                      Text(
                        phase,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: phaseColor,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$secondsInPhase s',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: phaseColor,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppConstants.paddingM),
        if (cycles > 1)
          Text(
            'Ciclo $currentCycle de $cycles',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        const SizedBox(height: 4),
        Text(
          '${widget.remainingSeconds}s restantes',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
