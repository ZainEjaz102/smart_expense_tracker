import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import '../services/ocr_service.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? existingExpense;
  final int? index; // null if new expense

  const AddExpenseScreen({Key? key, this.existingExpense, this.index}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final controller = Get.find<ExpenseController>();
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final dateCtrl = TextEditingController();
  final categoryCtrl = TextEditingController();
  final ocr = OCRService();
  File? image;

  @override
  void initState() {
    super.initState();
    // Pre-fill if editing
    if (widget.existingExpense != null) {
      titleCtrl.text = widget.existingExpense!.title;
      amountCtrl.text = widget.existingExpense!.amount.toString();
      dateCtrl.text = widget.existingExpense!.date.toString().split(' ')[0];
      categoryCtrl.text = widget.existingExpense!.category ?? '';
    }
  }

  /// Capture receipt and extract text
  Future<void> pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.camera);
      if (picked != null) {
        setState(() => image = File(picked.path));

        final extractedText = await ocr.extractText(image!);

        setState(() {
          titleCtrl.text = _extractVendor(extractedText);
          amountCtrl.text = _extractAmount(extractedText);
          dateCtrl.text = _extractDate(extractedText);
        });
      }
    } catch (e) {
      Get.snackbar('Camera Error', 'Failed to capture receipt: $e',
          backgroundColor: Colors.red.withOpacity(0.2));
    }
  }

  String _extractAmount(String text) {
    final lines = text.split('\n').map((e) => e.trim()).toList();
    String found = '';
    for (final line in lines) {
      if (line.toLowerCase().contains('total') ||
          line.toLowerCase().contains('amount') ||
          line.toLowerCase().contains('rs') ||
          line.toLowerCase().contains('grand')) {
        final numMatch = RegExp(r'(\d+[.,]?\d{0,2})').firstMatch(line);
        if (numMatch != null) {
          found = numMatch.group(1)!.replaceAll(',', '');
          break;
        }
      }
    }
    if (found.isEmpty) {
      final allNums = RegExp(r'(\d+[.,]?\d{0,2})')
          .allMatches(text)
          .map((m) => double.tryParse(m.group(1)!.replaceAll(',', '')) ?? 0)
          .toList();
      if (allNums.isNotEmpty) {
        found = allNums.reduce((a, b) => a > b ? a : b).toStringAsFixed(2);
      }
    }
    return found;
  }

  String _extractVendor(String text) {
    final lines = text.split('\n').map((e) => e.trim()).toList();
    for (final line in lines) {
      if (line.isNotEmpty &&
          !RegExp(r'\d').hasMatch(line) &&
          !line.toLowerCase().contains('invoice') &&
          !line.toLowerCase().contains('date') &&
          !line.toLowerCase().contains('bill') &&
          !line.toLowerCase().contains('total') &&
          line.length > 2) {
        return line;
      }
    }
    return 'Unknown Vendor';
  }

  String _extractDate(String text) {
    final patterns = [
      RegExp(r'(\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4})'),
      RegExp(r'(\d{4}[\/\-]\d{1,2}[\/\-]\d{1,2})'),
    ];
    for (var p in patterns) {
      final match = p.firstMatch(text);
      if (match != null) return match.group(0)!;
    }
    return DateTime.now().toString().split(' ')[0];
  }

  void saveExpense() {
    if (titleCtrl.text.isEmpty || amountCtrl.text.isEmpty) {
      Get.snackbar('Missing Fields', 'Please fill all required fields.',
          backgroundColor: Colors.orange.withOpacity(0.2));
      return;
    }

    final exp = Expense(
      title: titleCtrl.text,
      amount: double.tryParse(amountCtrl.text) ?? 0,
      category: categoryCtrl.text,
      date: DateTime.tryParse(dateCtrl.text) ?? DateTime.now(),
    );

    if (widget.index != null) {
      controller.updateExpense(widget.index!, exp);
    } else {
      controller.addExpense(exp);
    }
    Get.back();
  }

  void deleteExpense() {
    if (widget.index != null) {
      controller.deleteExpense(widget.index!);
      Get.back();
    }
  }

  Future<void> exportCSV(DateTime start, DateTime end) async {
    final filtered = controller.expenses.where((e) =>
    e.date.isAfter(start.subtract(const Duration(days: 1))) &&
        e.date.isBefore(end.add(const Duration(days: 1))));

    final csv = StringBuffer();
    csv.writeln('Title,Amount,Category,Date');
    for (var e in filtered) {
      csv.writeln('${e.title},${e.amount},${e.category ?? ''},${e.date.toIso8601String()}');
    }

    final dir = await getApplicationDocumentsDirectory();
    final file =
    File('${dir.path}/expenses_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(csv.toString());

    Get.snackbar('Exported', 'CSV exported to ${file.path}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.index != null ? 'Edit Expense' : 'Add Expense'),
        actions: [
          IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () {
                final now = DateTime.now();
                exportCSV(now.subtract(const Duration(days: 30)), now);
              }),
          if (widget.index != null)
            IconButton(icon: const Icon(Icons.delete), onPressed: deleteExpense)
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image != null)
              Image.file(image!, height: 180, fit: BoxFit.cover)
            else
              const Icon(Icons.receipt_long, size: 120, color: Colors.grey),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Capture Receipt'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title / Vendor'),
            ),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            TextField(
              controller: dateCtrl,
              decoration: const InputDecoration(labelText: 'Date'),
            ),
            TextField(
              controller: categoryCtrl,
              decoration: const InputDecoration(labelText: 'Category (optional)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: saveExpense,
                child: Text(widget.index != null ? 'Update Expense' : 'Save Expense'))
          ],
        ),
      ),
    );
  }
}