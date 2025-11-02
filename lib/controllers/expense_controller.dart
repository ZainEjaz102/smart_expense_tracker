import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../models/expense_model.dart';

class ExpenseController extends GetxController {
  var expenses = <Expense>[].obs;
  late Box<Expense> expenseBox;

  @override
  void onInit() async {
    super.onInit();
    expenseBox = await Hive.openBox<Expense>('expenses');
    expenses.assignAll(expenseBox.values.toList());
  }

  void addExpense(Expense expense) {
    expenseBox.add(expense);
    expenses.add(expense);
  }

  void deleteExpense(Expense expense) {
    expense.delete();
    expenses.remove(expense);
  }

  void editExpense(int index, Expense updated) {
    expenseBox.putAt(index, updated);
    expenses[index] = updated;
  }

  List<Expense> searchExpenses(String query) {
    return expenses
        .where((e) =>
    e.title.toLowerCase().contains(query.toLowerCase()) ||
        e.category.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}