part of 'transaction_bloc.dart';

enum TransactionViewMode { day, month, year }

abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  final List<Transaction> filteredTransactions;
  final DateTime selectedDate;
  final TransactionViewMode viewMode;

  const TransactionLoaded({
    required this.transactions,
    required this.filteredTransactions,
    required this.selectedDate,
    this.viewMode = TransactionViewMode.month,
  });

  TransactionLoaded copyWith({
    List<Transaction>? transactions,
    List<Transaction>? filteredTransactions,
    DateTime? selectedDate,
    TransactionViewMode? viewMode,
  }) {
    return TransactionLoaded(
      transactions: transactions ?? this.transactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      selectedDate: selectedDate ?? this.selectedDate,
      viewMode: viewMode ?? this.viewMode,
    );
  }

  @override
  List<Object> get props => [
    transactions,
    filteredTransactions,
    selectedDate,
    viewMode,
  ];
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError({required this.message});

  @override
  List<Object> get props => [message];
}
