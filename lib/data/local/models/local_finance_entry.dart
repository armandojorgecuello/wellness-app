import 'package:isar/isar.dart';
import '../../../models/finance_entry.dart';

part 'local_finance_entry.g.dart';

/// Modelo embebido para transacciones.
@embedded
class LocalTransaction {
  late double amount;
  late String category;
  String? emotion;

  static LocalTransaction fromDomain(Transaction t) {
    return LocalTransaction()
      ..amount = t.amount
      ..category = t.category
      ..emotion = t.emotion;
  }

  Transaction toDomain() {
    return Transaction(
      amount: amount,
      category: category,
      emotion: emotion,
    );
  }
}

/// Modelo local de Isar para FinanceEntry.
@collection
class LocalFinanceEntry {
  Id id = Isar.autoIncrement;

  String? firestoreId;

  @Index()
  late String userId;

  @Index()
  late DateTime date;

  late List<LocalTransaction> transactions;
  late bool hadWorry;

  @Index()
  late bool needsSync;

  String? pendingOperation;
  late DateTime lastModified;

  static LocalFinanceEntry fromDomain(FinanceEntry entry, String userId) {
    return LocalFinanceEntry()
      ..firestoreId = entry.id
      ..userId = userId
      ..date = entry.date
      ..transactions = entry.transactions.map(LocalTransaction.fromDomain).toList()
      ..hadWorry = entry.hadWorry
      ..needsSync = entry.id == null
      ..pendingOperation = entry.id == null ? 'create' : null
      ..lastModified = DateTime.now();
  }

  FinanceEntry toDomain() {
    return FinanceEntry(
      id: firestoreId,
      date: date,
      transactions: transactions.map((t) => t.toDomain()).toList(),
      hadWorry: hadWorry,
    );
  }

  void markAsSynced(String newFirestoreId) {
    firestoreId = newFirestoreId;
    needsSync = false;
    pendingOperation = null;
  }
}
