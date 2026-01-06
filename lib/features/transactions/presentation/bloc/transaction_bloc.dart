import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/add_transaction.dart';
import '../../domain/usecases/get_transactions.dart';
import '../../../../core/usecases/usecase.dart';
import 'package:uuid/uuid.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final GetTransactions getTransactions;
  final AddTransaction addTransaction;

  TransactionBloc({required this.getTransactions, required this.addTransaction})
    : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransactionEvent>(_onAddTransaction);
    on<ChangeFilterEvent>(_onChangeFilter);
    on<ChangeViewModeEvent>(_onChangeViewMode);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    final result = await getTransactions(NoParams());
    result.fold(
      (failure) =>
          emit(const TransactionError(message: 'Failed to load transactions')),
      (transactions) {
        // Default filter: Current Month
        final now = DateTime.now();
        final filtered = _filterTransactions(
          transactions,
          now,
          TransactionViewMode.month,
        );
        emit(
          TransactionLoaded(
            transactions: transactions,
            filteredTransactions: filtered,
            selectedDate: now,
          ),
        );
      },
    );
  }

  Future<void> _onAddTransaction(
    AddTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    if (state is! TransactionLoaded) return;
    final currentState = state as TransactionLoaded;

    final newTransaction = Transaction(
      id: const Uuid().v4(),
      title: event.title,
      amount: event.amount,
      date: DateTime.now(), // For simplicity, adding for "now".
    );

    final result = await addTransaction(AddTransactionParams(newTransaction));
    result.fold(
      (failure) =>
          emit(const TransactionError(message: 'Failed to add transaction')),
      (_) {
        // Reload or update list manually
        final updatedList = List<Transaction>.from(currentState.transactions)
          ..add(newTransaction);
        final filtered = _filterTransactions(
          updatedList,
          currentState.selectedDate,
          currentState.viewMode,
        );
        emit(
          currentState.copyWith(
            transactions: updatedList,
            filteredTransactions: filtered,
          ),
        );
      },
    );
  }

  void _onChangeFilter(
    ChangeFilterEvent event,
    Emitter<TransactionState> emit,
  ) {
    if (state is! TransactionLoaded) return;
    final currentState = state as TransactionLoaded;

    final filtered = _filterTransactions(
      currentState.transactions,
      event.newDate,
      currentState.viewMode,
    );

    emit(
      currentState.copyWith(
        selectedDate: event.newDate,
        filteredTransactions: filtered,
      ),
    );
  }

  Future<void> _onChangeViewMode(
    ChangeViewModeEvent event,
    Emitter<TransactionState> emit,
  ) async {
    if (state is! TransactionLoaded) return;
    final currentState = state as TransactionLoaded;

    final filtered = _filterTransactions(
      currentState.transactions,
      currentState.selectedDate,
      event.viewMode,
    );

    emit(
      currentState.copyWith(
        viewMode: event.viewMode,
        filteredTransactions: filtered,
      ),
    );
  }

  List<Transaction> _filterTransactions(
    List<Transaction> all,
    DateTime selectedDate,
    TransactionViewMode viewMode,
  ) {
    return all.where((t) {
      switch (viewMode) {
        case TransactionViewMode.day:
          return t.date.year == selectedDate.year &&
              t.date.month == selectedDate.month &&
              t.date.day == selectedDate.day;
        case TransactionViewMode.month:
          return t.date.year == selectedDate.year &&
              t.date.month == selectedDate.month;
        case TransactionViewMode.year:
          return t.date.year == selectedDate.year;
      }
    }).toList();
  }
}
