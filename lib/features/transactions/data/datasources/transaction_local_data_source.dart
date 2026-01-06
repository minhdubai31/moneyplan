import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getLastTransactions();
  Future<void> cacheTransaction(TransactionModel transactionToCache);
}

const CACHED_TRANSACTIONS = 'CACHED_TRANSACTIONS';

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final SharedPreferences sharedPreferences;

  TransactionLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<TransactionModel>> getLastTransactions() {
    final jsonStringList = sharedPreferences.getStringList(CACHED_TRANSACTIONS);
    if (jsonStringList != null) {
      return Future.value(
        jsonStringList
            .map(
              (transaction) =>
                  TransactionModel.fromJson(json.decode(transaction)),
            )
            .toList(),
      );
    } else {
      return Future.value([]);
    }
  }

  @override
  Future<void> cacheTransaction(TransactionModel transactionToCache) {
    final List<String> transactions =
        sharedPreferences.getStringList(CACHED_TRANSACTIONS) ?? [];
    transactions.add(json.encode(transactionToCache.toJson()));
    return sharedPreferences.setStringList(CACHED_TRANSACTIONS, transactions);
  }
}
