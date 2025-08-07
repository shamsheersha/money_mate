import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:moneymate_mt/data/datasources/transaction.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_event.dart';
import 'package:moneymate_mt/logic/blocs/transaction/transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc() : super(TransactionInitial()) {
    on<AddTransaction>(_onAddTransaction);
    on<EditTransaction>(_onEditTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<LoadTransactions>(_onLoadTransactions);
    on<FilterTransactions>(_onFilterTransactions);
    on<SortTransactions>(_onSortTransactions);
    on<SearchTransactionsByDateRange>(_onSearchTransactionsByDateRange);
  }

  Future<void> _onAddTransaction(AddTransaction event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      await box.add(event.transaction);
      final userTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.transaction.userId)
          .toList();
      emit(TransactionLoaded(userTransactions));
    } catch (e) {
      emit(TransactionError('Failed to add transaction: $e'));
    }
  }

  Future<void> _onEditTransaction(EditTransaction event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      await box.putAt(event.index, event.transaction);
      final userTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.transaction.userId)
          .toList();
      emit(TransactionLoaded(userTransactions));
    } catch (e) {
      emit(TransactionError('Failed to edit transaction: $e'));
    }
  }

  Future<void> _onDeleteTransaction(DeleteTransaction event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      final allTransactions = box.values.map((e) => e as Transaction).toList();
      final userTransactions = allTransactions.where((t) => t.userId == event.userId).toList();
      
      if (event.index < userTransactions.length) {
        final transactionToDelete = userTransactions[event.index];
        final globalIndex = allTransactions.indexOf(transactionToDelete);
        await box.deleteAt(globalIndex);
      }
      
      final updatedUserTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.userId)
          .toList();
      emit(TransactionLoaded(updatedUserTransactions));
    } catch (e) {
      emit(TransactionError('Failed to delete transaction: $e'));
    }
  }

  Future<void> _onLoadTransactions(LoadTransactions event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      final userTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.userId)
          .toList();
      emit(TransactionLoaded(userTransactions));
    } catch (e) {
      emit(TransactionError('Failed to load transactions: $e'));
    }
  }

  Future<void> _onFilterTransactions(FilterTransactions event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      final userTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.userId)
          .toList();
      
      final filteredTransactions = userTransactions.where((transaction) {
        final typeMatch = event.type.isEmpty || transaction.type == event.type;
        final categoryMatch = event.category.isEmpty || transaction.category == event.category;
        return typeMatch && categoryMatch;
      }).toList();
      emit(TransactionLoaded(filteredTransactions));
    } catch (e) {
      emit(TransactionError('Failed to filter transactions: $e'));
    }
  }

  Future<void> _onSortTransactions(SortTransactions event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      final userTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.userId)
          .toList();
      
      switch (event.sortBy) {
        case 'amount':
          userTransactions.sort((a, b) => a.amount.compareTo(b.amount));
          break;
        case 'date':
          userTransactions.sort((a, b) => a.date.compareTo(b.date));
          break;
      }
      emit(TransactionLoaded(userTransactions));
    } catch (e) {
      emit(TransactionError('Failed to sort transactions: $e'));
    }
  }

  Future<void> _onSearchTransactionsByDateRange(SearchTransactionsByDateRange event, Emitter<TransactionState> emit) async {
    try {
      final box = Hive.box('transactions');
      final userTransactions = box.values
          .map((e) => e as Transaction)
          .where((transaction) => transaction.userId == event.userId)
          .toList();
      
      final filteredTransactions = userTransactions.where((transaction) {
        return transaction.date.isAfter(event.startDate) && transaction.date.isBefore(event.endDate);
      }).toList();
      emit(TransactionLoaded(filteredTransactions));
    } catch (e) {
      emit(TransactionError('Failed to search transactions by date range: $e'));
    }
  }
}
