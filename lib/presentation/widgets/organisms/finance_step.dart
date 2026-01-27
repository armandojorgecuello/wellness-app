import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../domain/entities/finance_entry_entity.dart';
import '../organisms/finance_step_content.dart';

class FinanceStepBuilder {
  static Step build({
    required BuildContext context,
    required int currentStep,
    required bool hadFinancialWorry,
    required List<TransactionEntity> transactions,
    required List<String> availableEmotions,
    required ValueChanged<bool> onWorryChanged,
    required Function(TransactionEntity) onTransactionAdded,
  }) {
    return Step(
      title: Text(AppLocalizations.of(context)!.finance),
      isActive: currentStep >= 2,
      content: FinanceStepContent(
        hadFinancialWorry: hadFinancialWorry,
        transactions: transactions,
        availableEmotions: availableEmotions,
        onWorryChanged: onWorryChanged,
        onTransactionAdded: onTransactionAdded,
      ),
    );
  }
}
