enum ExpenseType {
  fuel,
  maintenance,
  insurance,
  cleaning,
  other,
}
enum RecurrenceType {
  none,      // مرة واحدة
  weekly,    // أسبوعي
  monthly,   // شهري
  yearly,    // سنوي
}

class Expense {
  final String id;
  final String carId;
  final ExpenseType type;
  final double amount;
  final DateTime date;
  final RecurrenceType recurrence;
  final String? notes;
  final DateTime createdAt;
  
  Expense({
    required this.id,
    required this.carId,
    required this.type,
    required this.amount,
    required this.date,
    this.recurrence = RecurrenceType.none,
    this.notes,
    required this.createdAt,
  });
}