import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'expense_item.dart';

class ExpenseNotifier extends StateNotifier<List<ExpenseItem>> {
  ExpenseNotifier() : super([]);

  void addExpense(ExpenseItem item) {
    state = [...state, item];
  }

  double get totalIncome =>
      state.where((e) => e.type == "รายรับ")
           .fold<double>(0.0, (sum, e) => sum + e.amount);

  double get totalExpense =>
      state.where((e) => e.type == "รายจ่าย")
           .fold<double>(0.0, (sum, e) => sum + e.amount);

  double get balance => totalIncome - totalExpense;
}

final expenseProvider =
    StateNotifierProvider<ExpenseNotifier, List<ExpenseItem>>(
  (ref) => ExpenseNotifier(),
);
