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
    DateTime? startDate;
    DateTime? endDate;

    return Scaffold(
      backgroundColor: Get.isDarkMode ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        title: const Text('Smart Expense Tracker'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Export CSV',
            onPressed: () async {
              final path = await controller.exportToCSV(controller.expenses);
              Get.snackbar('Exported', 'File saved to: $path',
                  backgroundColor: Colors.green.withOpacity(0.3));
            },
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle Theme',
            onPressed: () => Get.changeThemeMode(
                Get.isDarkMode ? ThemeMode.light : ThemeMode.dark),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // 🔍 Search Bar
            TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                filled: true,
                fillColor: Get.isDarkMode ? Colors.grey[850] : Colors.white,
                hintText: 'Search by title or category',
                prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => controller.update(),
            ),
            const SizedBox(height: 10),

            // 📅 Filter Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.date_range),
                  label: const Text("Start Date"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white),
                  onPressed: () async {
                    startDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    controller.update();
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.date_range),
                  label: const Text("End Date"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white),
                  onPressed: () async {
                    endDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    controller.update();
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 📋 Expense List
            Expanded(
              child: Obx(() {
                final query = searchCtrl.text;
                List<Expense> list = query.isEmpty
                    ? controller.expenses
                    : controller.searchExpenses(query);

                if (startDate != null || endDate != null) {
                  list = controller.filterByDate(startDate, endDate);
                }

                if (list.isEmpty) {
                  return const Center(
                    child: Text(
                      'No expenses found',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    Expense exp = list[index];
                    return Card(
                      color: Get.isDarkMode
                          ? Colors.grey[900]
                          : Colors.white,
                      margin: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 4),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepPurple,
                          child: const Icon(Icons.receipt, color: Colors.white),
                        ),
                        title: Text(
                          exp.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Text(
                          '${exp.category} • ${exp.date.toLocal().toString().split(' ')[0]}',
                          style: const TextStyle(fontSize: 13),
                        ),
                        trailing: Text(
                          'Rs. ${exp.amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple),
                        ),
                        onTap: () => Get.to(() => AddExpenseScreen(
                        )),
                        onLongPress: () => controller.deleteExpenseObj(exp),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),

      // ➕ Floating Add Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: () => Get.to(() => AddExpenseScreen()),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}