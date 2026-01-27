import '../../domain/entities/finance_entry_entity.dart';
import '../../models/finance_entry.dart';

class FinanceEntryMapper {
  static FinanceEntryEntity toEntity(FinanceEntry model) {
    return FinanceEntryEntity(
      id: model.id,
      date: model.date,
      transactions: model.transactions
          .map((t) => TransactionEntity(
                amount: t.amount,
                category: t.category,
                emotion: t.emotion,
              ))
          .toList(),
      hadWorry: model.hadWorry,
    );
  }
  
  static FinanceEntry toModel(FinanceEntryEntity entity) {
    return FinanceEntry(
      id: entity.id,
      date: entity.date,
      transactions: entity.transactions
          .map((t) => Transaction(
                amount: t.amount,
                category: t.category,
                emotion: t.emotion,
              ))
          .toList(),
      hadWorry: entity.hadWorry,
    );
  }
}
