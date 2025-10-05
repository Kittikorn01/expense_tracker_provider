import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/my_transaction.dart';
import '../providers/transaction_provider.dart';

class EditTransactionScreen extends StatefulWidget {
  const EditTransactionScreen({super.key, required this.transaction});
  final MyTransaction transaction;

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late DateTime _date;
  late TransactionType _type;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.transaction.title);
    _amountCtrl = TextEditingController(
      text: widget.transaction.amount.toString(),
    );
    _date = widget.transaction.date;
    _type = widget.transaction.type;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.transaction.copyWith(
      title: _titleCtrl.text.trim(),
      amount:
          double.tryParse(_amountCtrl.text.trim()) ?? widget.transaction.amount,
      date: _date,
      type: _type,
    );

    await context.read<TransactionProvider>().updateTransaction(
      widget.transaction.id!,
      updated,
    );

    if (!mounted) return;
    Navigator.pop(context); // กลับหน้าหลัก
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('อัปเดตรายการเรียบร้อย')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: const Text('แก้ไขรายการ')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'ชื่อรายการ'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'กรอกชื่อรายการ' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'จำนวนเงิน'),
                validator: (v) => (double.tryParse(v ?? '') == null)
                    ? 'กรอกจำนวนเงินให้ถูกต้อง'
                    : null,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text('วันที่: ${DateFormat.yMMMd().format(_date)}'),
                  ),
                  TextButton(onPressed: _pickDate, child: Text('เลือกวันที่')),
                ],
              ),
              SizedBox(height: 8),
              DropdownButtonFormField<TransactionType>(
                value: _type,
                items: const [
                  DropdownMenuItem(
                    value: TransactionType.income,
                    child: Text('รับ'),
                  ),
                  DropdownMenuItem(
                    value: TransactionType.expense,
                    child: Text('จ่าย'),
                  ),
                ],
                onChanged: (v) => setState(() => _type = v!),
                decoration: const InputDecoration(labelText: 'ประเภท'),
              ),

              SizedBox(height: 10),
              Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('ปรับปรุงข้อมูล'),
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
