import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'expense_provider.dart';
import 'expense_item.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  String selectedType = "รายรับ";

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void addNewExpense() {
    final title = titleController.text.trim();
    final amountText = amountController.text.trim();
    if (title.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบ")),
      );
      return;
    }
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกจำนวนเงินให้ถูกต้อง")),
      );
      return;
    }

    final notifier = ref.read(expenseProvider.notifier);
    notifier.addExpense(ExpenseItem(title: title, amount: amount, type: selectedType));
    titleController.clear();
    amountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseProvider);
    final notifier = ref.watch(expenseProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("บันทึกรายรับ-รายจ่าย")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "ชื่อรายการ"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "จำนวนเงิน"),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text("ประเภท: "),
                DropdownButton<String>(
                  value: selectedType,
                  items: const [
                    DropdownMenuItem(value: "รายรับ", child: Text("รายรับ")),
                    DropdownMenuItem(value: "รายจ่าย", child: Text("รายจ่าย")),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedType = value;
                      });
                    }
                  },
                ),
              ],
            ),
            ElevatedButton(onPressed: addNewExpense, child: const Text("เพิ่มรายการ")),
            const SizedBox(height: 16),
            Text("รวมรายรับ: ${notifier.totalIncome.toStringAsFixed(2)} บาท"),
            Text("รวมรายจ่าย: ${notifier.totalExpense.toStringAsFixed(2)} บาท"),
            Text("คงเหลือ: ${notifier.balance.toStringAsFixed(2)} บาท"),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final item = expenses[index];
                  return ListTile(
                    leading: Icon(
                      item.type == "รายรับ" ? Icons.arrow_downward : Icons.arrow_upward,
                      color: item.type == "รายรับ" ? Colors.green : Colors.red,
                    ),
                    title: Text(item.title),
                    subtitle: Text("${item.amount.toStringAsFixed(2)} บาท"),
                    trailing: Text(item.type),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
