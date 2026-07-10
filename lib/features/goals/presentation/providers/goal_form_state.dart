import 'package:equatable/equatable.dart';

class GoalFormState extends Equatable {
  final String name;
  final String targetAmount;
  final DateTime? targetDate;
  final String iconKey;
  final String colorKey;
  final bool isSaving;
  final String? errorMessage;
  final bool success;

  const GoalFormState({
    required this.name,
    required this.targetAmount,
    this.targetDate,
    required this.iconKey,
    required this.colorKey,
    required this.isSaving,
    this.errorMessage,
    required this.success,
  });

  factory GoalFormState.initial() {
    return const GoalFormState(
      name: '',
      targetAmount: '',
      targetDate: null,
      iconKey: 'laptop', // default icon
      colorKey: '0xFF1390D8', // default color
      isSaving: false,
      errorMessage: null,
      success: false,
    );
  }

  GoalFormState copyWith({
    String? name,
    String? targetAmount,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? iconKey,
    String? colorKey,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
    bool? success,
  }) {
    return GoalFormState(
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      targetDate: clearTargetDate ? null : targetDate ?? this.targetDate,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [
    name,
    targetAmount,
    targetDate,
    iconKey,
    colorKey,
    isSaving,
    errorMessage,
    success,
  ];
}
