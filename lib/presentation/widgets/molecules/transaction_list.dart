import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

import '../../../config/constants.dart';
import '../../../config/theme.dart';
import '../../../domain/entities/finance_entry_entity.dart';
import '../atoms/outlined_button.dart';

class TransactionList extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final VoidCallback onAddTransaction;

  const TransactionList({
    super.key,
    required this.transactions,
    required this.onAddTransaction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          AppLocalizations.of(context)!.todaysExpenses,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppConstants.paddingS),
        if (transactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.noExpensesRecordedToday,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ),
          ),
        ...transactions.map((t) => Card(
              margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
              child: ListTile(
                title: Text(
                  t.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: t.emotion != null
                    ? Text(
                        t.emotion!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : null,
                trailing: Text(
                  '\$${t.amount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.financeColor,
                      ),
                ),
              ),
            )),
        const SizedBox(height: AppConstants.paddingM),
        OutlinedButtonAtom(
          text: AppLocalizations.of(context)!.addExpense,
          onPressed: onAddTransaction,
          icon: Icons.add,
        ),
      ],
    );
  }
}
