import 'package:equatable/equatable.dart';

abstract class CategoryFailure extends Equatable {
  final String message;
  const CategoryFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class CategoryValidationFailure extends CategoryFailure {
  const CategoryValidationFailure(String message) : super(message);
}

class CategoryDatabaseFailure extends CategoryFailure {
  const CategoryDatabaseFailure(String message) : super(message);
}
