part of 'transaction_bloc.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object> get props => [];
}

class LoadTransactions extends TransactionEvent {}

class AddTransactionEvent extends TransactionEvent {
  final String title;
  final double amount;

  const AddTransactionEvent(this.title, this.amount);

  @override
  List<Object> get props => [title, amount];
}

class ChangeFilterEvent extends TransactionEvent {
  final DateTime newDate;

  const ChangeFilterEvent(this.newDate);

  @override
  List<Object> get props => [newDate];
}

class ChangeViewModeEvent extends TransactionEvent {
  final TransactionViewMode viewMode;

  const ChangeViewModeEvent(this.viewMode);

  @override
  List<Object> get props => [viewMode];
}
