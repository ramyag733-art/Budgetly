import 'package:equatable/equatable.dart';

abstract class GoalFailure extends Equatable {
  final String message;
  const GoalFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class GoalValidationFailure extends GoalFailure {
  const GoalValidationFailure(String message) : super(message);
}

class GoalDatabaseFailure extends GoalFailure {
  const GoalDatabaseFailure(String message) : super(message);
}

class GoalNotFoundFailure extends GoalFailure {
  const GoalNotFoundFailure(String message) : super(message);
}
