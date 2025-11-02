import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/expense_controller.dart';
import 'add_expense_screen.dart';
import '../models/expense_model.dart';

class HomeScreen extends StatelessWidget {
  final controller = Get.put(ExpenseController());
  final searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => Get.changeThemeMode(Get.isDarkMode ? ThemeMode.light : ThemeMode.dark),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Search by title or category',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => controller.update(),
            ),
          ),
          Expanded(
            child: Obx(() {
              final query = searchCtrl.text;
              final list = query.isEmpty
                  ? controller.expenses
                  : controller.searchExpenses(query);
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  Expense exp = list[index];
                  return ListTile(
                    title: Text(exp.title),
                    subtitle: Text('${exp.category} • ${exp.date.toLocal()}'),
                    trailing: Text('Rs. ${exp.amount.toStringAsFixed(2)}'),
                    onLongPress: () => controller.deleteExpense(exp),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => AddExpenseScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }
}