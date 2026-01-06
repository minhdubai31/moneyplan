import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../bloc/transaction_bloc.dart';

class TransactionFilter extends StatelessWidget {
  final DateTime selectedDate;
  final TransactionViewMode viewMode;
  final Function(DateTime) onDateChanged;
  final Function(TransactionViewMode) onViewModeChanged;

  const TransactionFilter({
    super.key,
    required this.selectedDate,
    required this.viewMode,
    required this.onDateChanged,
    required this.onViewModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DropdownButton<TransactionViewMode>(
              value: viewMode,
              items: TransactionViewMode.values.map((mode) {
                return DropdownMenuItem(
                  value: mode,
                  child: Text(mode.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (mode) {
                if (mode != null) {
                  onViewModeChanged(mode);
                }
              },
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                onDateChanged(_calculateDate(selectedDate, -1));
              },
            ),
            Text(
              _formatDate(selectedDate),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                onDateChanged(_calculateDate(selectedDate, 1));
              },
            ),
          ],
        ),
      ],
    );
  }

  DateTime _calculateDate(DateTime date, int offset) {
    switch (viewMode) {
      case TransactionViewMode.day:
        return date.add(Duration(days: offset));
      case TransactionViewMode.month:
        return DateTime(date.year, date.month + offset);
      case TransactionViewMode.year:
        return DateTime(date.year + offset);
    }
  }

  String _formatDate(DateTime date) {
    switch (viewMode) {
      case TransactionViewMode.day:
        return DateFormat('MMM d, yyyy').format(date);
      case TransactionViewMode.month:
        return DateFormat('MMMM yyyy').format(date);
      case TransactionViewMode.year:
        return DateFormat('yyyy').format(date);
    }
  }
}
