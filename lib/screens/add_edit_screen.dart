import 'package:expense_tracker_provider/models/my_transaction.dart';
import 'package:expense_tracker_provider/providers/transaction_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddEditScreen extends StatefulWidget {
  static const routeName = '/add-edit';
  const AddEditScreen({super.key});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  TransactionType _selectedType = TransactionType.income;

  Future<void> _insert() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) return;

    await context.read<TransactionProvider>().addMyTransaction(
      _titleController.text,
      double.parse(_amountController.text),
      DateTime.now(),
      _selectedType,
    );

    _titleController.clear();
    _amountController.clear();

    setState(() => _selectedType = TransactionType.income);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('เพิ่มข้อมูลเรียบร้อยแล้ว')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เพิ่มรายการรายรับรายจ่าย')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'ชื่อรายการ'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'จำนวนเงิน'),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<TransactionType>(
              value: _selectedType,
              decoration: const InputDecoration(labelText: 'ประเภท'),
              items: const [
                DropdownMenuItem(
                  value: TransactionType.income,
                  child: Text('รายรับ'),
                ),
                DropdownMenuItem(
                  value: TransactionType.expense,
                  child: Text('รายจ่าย'),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedType = value!);
              },
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('เพิ่มข้อมูล'),
                onPressed: _insert,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
