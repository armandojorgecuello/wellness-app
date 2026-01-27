class TransactionEntity {
  final double amount;
  final String category;
  final String? emotion;
  
  const TransactionEntity({
    required this.amount,
    required this.category,
    this.emotion,
  });
}

class FinanceEntryEntity {
  final String? id;
  final DateTime date;
  final List<TransactionEntity> transactions;
  final bool hadWorry;
  
  const FinanceEntryEntity({
    this.id,
    required this.date,
    required this.transactions,
    this.hadWorry = false,
  });
  
  double get totalSpent {
    return transactions.fold(0.0, (sum, t) => sum + t.amount);
  }
}
