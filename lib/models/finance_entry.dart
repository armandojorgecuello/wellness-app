import 'package:cloud_firestore/cloud_firestore.dart';

class Transaction {
  final double amount;
  final String category;
  final String? emotion;
  
  Transaction({
    required this.amount,
    required this.category,
    this.emotion,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'category': category,
      'emotion': emotion,
    };
  }
  
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      amount: (map['amount'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
      emotion: map['emotion'],
    );
  }
}

class FinanceEntry {
  final String? id;
  final DateTime date;
  final List<Transaction> transactions;
  final bool hadWorry;
  
  FinanceEntry({
    this.id,
    required this.date,
    required this.transactions,
    this.hadWorry = false,
  });
  
  factory FinanceEntry.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return FinanceEntry(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      transactions: (data['transactions'] as List<dynamic>)
          .map((t) => Transaction.fromMap(t as Map<String, dynamic>))
          .toList(),
      hadWorry: data['had_worry'] ?? false,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'had_worry': hadWorry,
    };
  }
  
  double get totalSpent {
    return transactions.fold(0.0, (sum, t) => sum + t.amount);
  }
}
