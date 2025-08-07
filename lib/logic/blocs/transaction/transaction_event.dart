import 'package:equatable/equatable.dart';
import 'package:moneymate_mt/data/datasources/transaction.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class AddTransaction extends TransactionEvent {
  final Transaction transaction;

  const AddTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class EditTransaction extends TransactionEvent {
  final int index;
  final Transaction transaction;

  const EditTransaction(this.index, this.transaction);

  @override
  List<Object?> get props => [index, transaction];
}

class DeleteTransaction extends TransactionEvent {
  final int index;
  final String userId;

  const DeleteTransaction(this.index, this.userId);

  @override
  List<Object?> get props => [index, userId];
}

class LoadTransactions extends TransactionEvent {
  final String userId;

  const LoadTransactions(this.userId);

  @override
  List<Object?> get props => [userId];
}

class FilterTransactions extends TransactionEvent {
  final String type;
  final String category;
  final String userId;

  const FilterTransactions(this.type, this.category, this.userId);

  @override
  List<Object?> get props => [type, category, userId];
}

class SortTransactions extends TransactionEvent {
  final String sortBy;
  final String userId;

  const SortTransactions(this.sortBy, this.userId);

  @override
  List<Object?> get props => [sortBy, userId];
}

class SearchTransactionsByDateRange extends TransactionEvent {
  final DateTime startDate;
  final DateTime endDate;
  final String userId;

  const SearchTransactionsByDateRange(this.startDate, this.endDate, this.userId);

  @override
  List<Object?> get props => [startDate, endDate, userId];
}
