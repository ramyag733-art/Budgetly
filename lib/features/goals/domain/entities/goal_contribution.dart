import 'package:equatable/equatable.dart';

class GoalContribution extends Equatable {
  final String id;
  final String goalId;
  final double amount;
  final DateTime date;
  final String? note;
  final DateTime updatedAt;
  final bool pendingSync;
  final DateTime? serverUpdatedAt;

  const GoalContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.date,
    this.note,
    required this.updatedAt,
    this.pendingSync = true,
    this.serverUpdatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    goalId,
    amount,
    date,
    note,
    updatedAt,
    pendingSync,
    serverUpdatedAt,
  ];

  GoalContribution copyWith({
    String? id,
    String? goalId,
    double? amount,
    DateTime? date,
    String? note,
    DateTime? updatedAt,
    bool? pendingSync,
    DateTime? serverUpdatedAt,
  }) {
    return GoalContribution(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
    );
  }
}
