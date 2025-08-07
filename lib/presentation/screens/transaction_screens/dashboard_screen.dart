import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:moneymate_mt/data/datasources/transaction.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_bloc.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_event.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_state.dart';
import 'package:moneymate_mt/data/datasources/local_storage.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _typeFilter = '';
  String _categoryFilter = '';
  String _sortBy = '';
  DateTime? _startDate;
  DateTime? _endDate;
  List<Transaction> _filteredTransactions = [];

  @override
  void initState() {
    super.initState();
    _loadUserTransactions();
  }

  Future<void> _loadUserTransactions() async {
    final userData = await LocalStorage.getUserData();
    final userId = userData['email'] ?? '';
    context.read<TransactionBloc>().add(LoadTransactions(userId));
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt, color: Colors.white),
            onPressed: () => _showFilterSheet(context),
            tooltip: 'Filter Transactions',
          ),
        ],
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TransactionLoaded) {
            final transactions = state.transactions;
            final totalIncome = transactions
                .where((transaction) => transaction.type == 'Income')
                .fold(0.0, (sum, transaction) => sum + transaction.amount);
            final totalExpense = transactions
                .where((transaction) => transaction.type == 'Expense')
                .fold(0.0, (sum, transaction) => sum + transaction.amount);
            final currentBalance = totalIncome - totalExpense;

            final now = DateTime.now();
            final currentMonth = DateTime(now.year, now.month);
            final monthlyTransactions = transactions.where((t) {
              final transactionMonth = DateTime(t.date.year, t.date.month);
              return transactionMonth.isAtSameMomentAs(currentMonth);
            }).toList();

            final monthlyIncome = monthlyTransactions
                .where((t) => t.type == 'Income')
                .fold(0.0, (sum, t) => sum + t.amount);
            final monthlyExpense = monthlyTransactions
                .where((t) => t.type == 'Expense')
                .fold(0.0, (sum, t) => sum + t.amount);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Total Income',
                          totalIncome,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildSummaryCard(
                          'Total Expenses',
                          totalExpense,
                          Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    'Current Balance',
                    currentBalance,
                    currentBalance >= 0 ? Colors.blue : Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Avg Income/Month',
                          monthlyIncome,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildSummaryCard(
                          'Avg Expense/Month',
                          monthlyExpense,
                          Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  if (transactions.isNotEmpty) ...[
                    const Text(
                      'Transaction Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(
                              value: totalIncome,
                              title: 'Income',
                              color: Colors.green,
                              radius: 60,
                            ),
                            PieChartSectionData(
                              value: totalExpense,
                              title: 'Expense',
                              color: Colors.red,
                              radius: 60,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          } else if (state is TransactionError) {
            return Center(child: Text(state.message));
          } else {
            return const Center(child: Text('No transactions found'));
          }
        },
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Card(
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilteredResults(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: _filteredTransactions.isEmpty
              ? const Center(child: Text('No transactions found.'))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final t = _filteredTransactions[index];
                    return ListTile(
                      leading: Icon(
                        t.type == 'Income'
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: t.type == 'Income' ? Colors.green : Colors.red,
                      ),
                      title: Text(t.description),
                      subtitle: Text(
                        '${t.category} | ${t.date.toString().split(' ')[0]}',
                      ),
                      trailing: Text(
                        (t.type == 'Income' ? '+' : '-') +
                            t.amount.toStringAsFixed(2),
                        style: TextStyle(
                          color: t.type == 'Income' ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  void _showFilterSheet(BuildContext context) async {
    final userData = await LocalStorage.getUserData();
    final userId = userData['email'] ?? '';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: _typeFilter,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: ['', 'Income', 'Expense'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value.isEmpty ? 'All' : value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() => _typeFilter = value ?? '');
                    },
                    
                  ),
                  const SizedBox(height: 12),
                  // Category filter
                  DropdownButtonFormField<String>(
                    value: _categoryFilter,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items:
                        [
                          '',
                          'Salary',
                          'Misc',
                          'Food',
                          'Transport',
                          'Bills',
                          'Rent',
                        ].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value.isEmpty ? 'All' : value),
                          );
                        }).toList(),
                    onChanged: (value) {
                      setModalState(() => _categoryFilter = value ?? '');
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _sortBy,
                    decoration: const InputDecoration(labelText: 'Sort By'),
                    items: ['', 'amount', 'date'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value.isEmpty ? 'None' : value.toUpperCase(),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() => _sortBy = value ?? '');
                    },
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 50,
                          color: Colors.grey[200],
                          child: TextButton(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    _startDate ??
                                    DateTime.now().subtract(
                                      const Duration(days: 30),
                                    ),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                setModalState(() => _startDate = picked);
                              }
                            },
                            child: Text(
                              _startDate == null
                                  ? 'Start Date'
                                  : _startDate!.toString().split(' ')[0],
                              style: TextStyle(color: Color(0xFF2E7D32)),),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 50,
                          color: Colors.grey[200],
                          child: TextButton(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _endDate ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                setModalState(() => _endDate = picked);
                              }
                            },
                            child: Text(
                              _endDate == null
                                  ? 'End Date'
                                  : _endDate!.toString().split(' ')[0],
                                  style: TextStyle(color: Color(0xFF2E7D32)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        context.read<TransactionBloc>().add(
                          FilterTransactions(
                            _typeFilter,
                            _categoryFilter,
                            userId,
                          ),
                        );
                        if (_sortBy.isNotEmpty) {
                          context.read<TransactionBloc>().add(
                            SortTransactions(_sortBy, userId),
                          );
                        }
                        if (_startDate != null && _endDate != null) {
                          context.read<TransactionBloc>().add(
                            SearchTransactionsByDateRange(
                              _startDate!,
                              _endDate!,
                              userId,
                            ),
                          );
                        }
                        await Future.delayed(const Duration(milliseconds: 200));
                        final state = context.read<TransactionBloc>().state;
                        if (state is TransactionLoaded) {
                          setState(() {
                            _filteredTransactions = state.transactions;
                          });
                        }
                        Navigator.pop(context);
                        _showFilteredResults(context);
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
