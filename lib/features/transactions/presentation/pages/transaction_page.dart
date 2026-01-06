import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/transaction.dart';
import '../bloc/transaction_bloc.dart';
import '../widgets/create_transaction_input.dart';
import '../widgets/transaction_filter.dart';
import '../widgets/transaction_summary.dart';

class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<TransactionBloc>()..add(LoadTransactions()),
      child: const TransactionView(),
    );
  }
}

class TransactionView extends StatelessWidget {
  const TransactionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Money Plan'), centerTitle: true),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TransactionError) {
            return Center(child: Text(state.message));
          } else if (state is TransactionLoaded) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TransactionFilter(
                    selectedDate: state.selectedDate,
                    viewMode: state.viewMode,
                    onDateChanged: (date) {
                      context.read<TransactionBloc>().add(
                        ChangeFilterEvent(date),
                      );
                    },
                    onViewModeChanged: (mode) {
                      context.read<TransactionBloc>().add(
                        ChangeViewModeEvent(mode),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TransactionSummary(
                    transactions: state.filteredTransactions,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: state.filteredTransactions.isEmpty
                      ? const Center(child: Text('No transactions found'))
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: state.filteredTransactions.length,
                          separatorBuilder: (context, index) => const Divider(),
                          itemBuilder: (context, index) {
                            final transaction =
                                state.filteredTransactions[index];
                            return _TransactionItem(transaction: transaction);
                          },
                        ),
                ),
                CreateTransactionInput(
                  onAdd: (title, amount) {
                    context.read<TransactionBloc>().add(
                      AddTransactionEvent(title, amount),
                    );
                  },
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final Transaction transaction;

  const _TransactionItem({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        transaction.title,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      subtitle: Text(
        DateFormat('MMM d, yyyy').format(transaction.date),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        NumberFormat.currency(symbol: '\$').format(transaction.amount),
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
