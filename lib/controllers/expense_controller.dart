import 'dart:io';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../models/expense_model.dart';

class ExpenseController extends GetxController {
  var expenses = <Expense>[].obs;
  late Box<Expense> expenseBox;

  @override
  void onInit() {
    super.onInit();
    _initBox();
  }

  Future<void> _initBox() async {
    expenseBox = await Hive.openBox<Expense>('expenses');
    expenses.assignAll(expenseBox.values.toList());
  }

  /// Add a new expense and persist it in Hive
  Future<void> addExpense(Expense expense) async {
    await expenseBox.add(expense);
    expenses.add(expense);
  }

  /// Update an existing expense by index
  Future<void> updateExpense(int index, Expense updated) async {
    if (index >= 0 && index < expenses.length) {
      await expenseBox.putAt(index, updated);
      expenses[index] = updated;
      expenses.refresh();
    }
  }

  /// Delete expense by index
  Future<void> deleteExpense(int index) async {
    if (index >= 0 && index < expenses.length) {
      await expenseBox.deleteAt(index);
      expenses.removeAt(index);
      expenses.refresh();
    }
  }

  /// Delete a single expense by object (optional)
  Future<void> deleteExpenseObj(Expense expense) async {
    await expense.delete();
    expenses.remove(expense);
  }

  /// Delete all expenses
  Future<void> clearAllExpenses() async {
    await expenseBox.clear();
    expenses.clear();
  }

  /// Search by title or category (case-insensitive)
  List<Expense> searchExpenses(String query) {
    final q = query.toLowerCase();
    return expenses
        .where((e) =>
    e.title.toLowerCase().contains(q) ||
        (e.category?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  /// Filter expenses by start and end dates
  List<Expense> filterByDate(DateTime? start, DateTime? end) {
    return expenses.where((e) {
      if (start != null && e.date.isBefore(start)) return false;
      if (end != null && e.date.isAfter(end)) return false;
      return true;
    }).toList();
  }

  /// Sort expenses by most recent
  void sortByDateDescending() {
    expenses.sort((a, b) => b.date.compareTo(a.date));
    expenses.refresh();
  }

  /// Export filtered expenses to CSV
  Future<String> exportToCSV(List<Expense> data) async {
    if (data.isEmpty) throw Exception('No data to export');

    final List<List<dynamic>> rows = [
      ['Title', 'Amount', 'Category', 'Date'],
      ...data.map((e) => [
        e.title,
        e.amount.toStringAsFixed(2),
        e.category ?? '',
        e.date.toIso8601String()
      ])
    ];

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();

    final timestamp =
    DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
    final file = File('${dir.path}/expenses_$timestamp.csv');

    await file.writeAsString(csv);
    return file.path;
  }
}