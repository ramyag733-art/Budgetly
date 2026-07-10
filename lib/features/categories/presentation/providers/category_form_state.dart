import 'package:equatable/equatable.dart';

class CategoryFormState extends Equatable {
  final String name;
  final String type; // 'income' | 'expense'
  final String icon;
  final String color;
  final bool isSaving;
  final bool success;
  final String? errorMessage;
  final String? newCategoryId;

  const CategoryFormState({
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.isSaving = false,
    this.success = false,
    this.errorMessage,
    this.newCategoryId,
  });

  factory CategoryFormState.initial() {
    return const CategoryFormState(
      name: '',
      type: 'expense',
      icon: 'more_horiz',
      color: '0xFF495057',
      isSaving: false,
      success: false,
      errorMessage: null,
      newCategoryId: null,
    );
  }

  CategoryFormState copyWith({
    String? name,
    String? type,
    String? icon,
    String? color,
    bool? isSaving,
    bool? success,
    String? errorMessage,
    String? newCategoryId,
    bool clearError = false,
  }) {
    return CategoryFormState(
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isSaving: isSaving ?? this.isSaving,
      success: success ?? this.success,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      newCategoryId: newCategoryId ?? this.newCategoryId,
    );
  }

  @override
  List<Object?> get props => [
    name,
    type,
    icon,
    color,
    isSaving,
    success,
    errorMessage,
    newCategoryId,
  ];
}
