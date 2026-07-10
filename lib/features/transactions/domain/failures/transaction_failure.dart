import 'package:equatable/equatable.dart';

abstract class TransactionFailure extends Equatable {
  final String message;
  const TransactionFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class TransactionValidationFailure extends TransactionFailure {
  const TransactionValidationFailure(String message) : super(message);
}

class TransactionDatabaseFailure extends TransactionFailure {
  const TransactionDatabaseFailure(String message) : super(message);
}
