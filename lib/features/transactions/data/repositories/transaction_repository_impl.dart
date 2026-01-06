import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions() async {
    try {
      final localTransactions = await localDataSource.getLastTransactions();
      return Right(localTransactions);
    } on CacheException {
      return const Left(CacheFailure('Cache Failure'));
    }
  }

  @override
  Future<Either<Failure, void>> addTransaction(Transaction transaction) async {
    try {
      final transactionModel = TransactionModel(
        id: transaction.id,
        title: transaction.title,
        amount: transaction.amount,
        date: transaction.date,
      );
      await localDataSource.cacheTransaction(transactionModel);
      return const Right(null);
    } on CacheException {
      return const Left(CacheFailure('Cache Failure'));
    }
  }
}
