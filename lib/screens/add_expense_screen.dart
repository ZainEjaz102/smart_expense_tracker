import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import '../services/ocr_service.dart';

class AddExpenseScreen extends StatefulWidget {
  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final controller = Get.find<ExpenseController>();
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final categoryCtrl = TextEditingController();
  File? image;
  final ocr = OCRService();

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      image = File(picked.path);
      final text = await ocr.extractText(image!);
      amountCtrl.text = _extractAmount(text);
      titleCtrl.text = _extractVendor(text);
      setState(() {});
    }
  }

  String _extractAmount(String text) {
    final reg = RegExp(r'\d+(\.\d{1,2})?');
    return reg.firstMatch(text)?.group(0) ?? '';
  }

  String _extractVendor(String text) {
    final lines = text.split('\n');
    return lines.isNotEmpty ? lines.first : 'Unknown Vendor';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Capture Receipt'),
            ),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount')),
            TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final exp = Expense(
                  title: titleCtrl.text,
                  amount: double.tryParse(amountCtrl.text) ?? 0.0,
                  category: categoryCtrl.text,
                  date: DateTime.now(),
                );
                controller.addExpense(exp);
                Get.back();
              },
              child: const Text('Save Expense'),
            )
          ],
        ),
      ),
    );
  }
}