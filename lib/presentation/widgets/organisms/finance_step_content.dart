import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';
import '../../../domain/entities/finance_entry_entity.dart';
import '../molecules/transaction_list.dart';
import '../organisms/transaction_dialog.dart';

class FinanceStepContent extends StatelessWidget {
  final bool hadFinancialWorry;
  final List<TransactionEntity> transactions;
  final List<String> availableEmotions;
  final ValueChanged<bool> onWorryChanged;
  final Function(TransactionEntity) onTransactionAdded;
  
  const FinanceStepContent({
    super.key,
    required this.hadFinancialWorry,
    required this.transactions,
    required this.availableEmotions,
    required this.onWorryChanged,
    required this.onTransactionAdded,
  });

  void _showAddTransactionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => TransactionDialog(
        availableEmotions: availableEmotions,
        onAdd: onTransactionAdded,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.howWasYourFinancialDay,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: context.getResponsiveFontSize(
                mobile: 16,
                tablet: 18,
                desktop: 20,
              ),
            ),
          ),
          SizedBox(height: padding),
          
          SwitchListTile(
            title: Text(AppLocalizations.of(context)!.didYouHaveFinancialWorriesToday),
            value: hadFinancialWorry,
            activeThumbColor: AppTheme.financeColor,
            contentPadding: EdgeInsets.zero,
            onChanged: onWorryChanged,
          ),
          
          SizedBox(height: padding),
          
          TransactionList(
            transactions: transactions,
            onAddTransaction: () => _showAddTransactionDialog(context),
          ),
        ],
      ),
    );
  }
}
