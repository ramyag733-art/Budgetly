import 'package:equatable/equatable.dart';

/// Base class for all budget-related failures.
abstract class BudgetFailure extends Equatable {
  final String message;
  const BudgetFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Fired when the domain validation rules reject the input (e.g., amount ≤ 0).
class BudgetValidationFailure extends BudgetFailure {
  const BudgetValidationFailure(String message) : super(message);
}

/// Fired when a Drift database operation throws.
class BudgetDatabaseFailure extends BudgetFailure {
  const BudgetDatabaseFailure(String message) : super(message);
}

/// Fired when a budget record is not found by its id.
class BudgetNotFoundFailure extends BudgetFailure {
  const BudgetNotFoundFailure(String message) : super(message);
}
