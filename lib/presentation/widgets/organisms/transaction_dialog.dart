import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/finance_entry_entity.dart';
import '../../../utils/validators.dart';

class TransactionDialog extends StatefulWidget {
  final List<String> availableEmotions;
  final Function(TransactionEntity) onAdd;
  
  const TransactionDialog({
    super.key,
    required this.availableEmotions,
    required this.onAdd,
  });

  @override
  State<TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<TransactionDialog> {
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _selectedCategory;
  
  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = [
      l10n.food,
      l10n.transport,
      l10n.entertainment,
      l10n.health,
      l10n.housing,
      l10n.other,
    ];
    _selectedCategory ??= categories.first;
    
    return AlertDialog(
      title: Text(l10n.addExpense),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixText: '\$',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) => Validators.validateAmount(value, context),
            ),
            const SizedBox(height: AppConstants.paddingM),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: InputDecoration(labelText: l10n.category),
              items: categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.pleaseEnter(l10n.category);
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              final amount = double.parse(_amountController.text);
              if (_selectedCategory != null) {
                widget.onAdd(TransactionEntity(
                  amount: amount,
                  category: _selectedCategory!,
                  emotion: widget.availableEmotions.isNotEmpty 
                      ? widget.availableEmotions.first 
                      : null,
                ));
                Navigator.pop(context);
              }
            }
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
