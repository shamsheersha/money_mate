import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:moneymate_mt/data/datasources/transaction.dart';
import 'package:moneymate_mt/data/datasources/local_storage.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_bloc.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_event.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final Transaction? transaction;
  final int? index;

  const AddEditTransactionScreen({super.key, this.transaction, this.index});

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _type = 'Income';
  String _category = 'Salary';
  final _dateController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toString();
      _type = widget.transaction!.type;
      _category = widget.transaction!.category;
      _dateController.text = DateFormat('yyyy-MM-dd').format(widget.transaction!.date);
      _descriptionController.text = widget.transaction!.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'Add Transaction' : 'Edit Transaction'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: ['Income', 'Expense'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _type = newValue!;
                    if (_type == 'Income') {
                      _category = 'Salary';
                    } else {
                      _category = 'Food';
                    }
                  });
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _getCategoryItems().map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _category = newValue!;
                  });
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(labelText: 'Date'),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    _dateController.text = DateFormat('yyyy-MM-dd').format(date);
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final userData = await LocalStorage.getUserData();
                    final userId = userData['email'] ?? '';
                    
                    final transaction = Transaction(
                      amount: double.parse(_amountController.text),
                      type: _type,
                      category: _category,
                      date: DateFormat('yyyy-MM-dd').parse(_dateController.text),
                      description: _descriptionController.text,
                      userId: userId,
                    );
                    if (widget.transaction == null) {
                      context.read<TransactionBloc>().add(AddTransaction(transaction));
                    } else {
                      context.read<TransactionBloc>().add(EditTransaction(widget.index!, transaction));
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(widget.transaction == null ? 'Add' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _getCategoryItems() {
    if (_type == 'Income') {
      return ['Salary', 'Misc'];
    } else {
      return ['Food', 'Transport', 'Bills', 'Rent', 'Misc'];
    }
  }
}
