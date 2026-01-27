import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';
import '../atoms/primary_button.dart';
import '../atoms/outlined_button.dart';

class StepperControls extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onContinue;
  final VoidCallback? onCancel;
  
  const StepperControls({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.onContinue,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    final isLastStep = currentStep >= totalSteps - 1;
    final l10n = AppLocalizations.of(context)!;
    
    return Padding(
      padding: EdgeInsets.only(top: padding * 1.5),
      child: Responsive(
        mobile: Column(
          children: [
            PrimaryButton(
              text: isLastStep ? l10n.save : l10n.next,
              onPressed: onContinue,
              icon: isLastStep ? Icons.check : Icons.arrow_forward,
            ),
            if (currentStep > 0) ...[
              SizedBox(height: padding),
              OutlinedButtonAtom(
                text: l10n.back,
                onPressed: onCancel,
              ),
            ],
          ],
        ),
        tablet: Row(
          children: [
            Expanded(
              child: PrimaryButton(
                text: isLastStep ? l10n.save : l10n.next,
                onPressed: onContinue,
                icon: isLastStep ? Icons.check : Icons.arrow_forward,
              ),
            ),
            if (currentStep > 0) ...[
              SizedBox(width: padding),
              Expanded(
                child: OutlinedButtonAtom(
                  text: l10n.back,
                  onPressed: onCancel,
                ),
              ),
            ],
          ],
        ),
        desktop: Row(
          children: [
            Expanded(
              child: PrimaryButton(
                text: isLastStep ? l10n.save : l10n.next,
                onPressed: onContinue,
                icon: isLastStep ? Icons.check : Icons.arrow_forward,
              ),
            ),
            if (currentStep > 0) ...[
              SizedBox(width: padding),
              Expanded(
                child: OutlinedButtonAtom(
                  text: l10n.back,
                  onPressed: onCancel,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
