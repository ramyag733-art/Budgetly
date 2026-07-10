import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  final String id;
  final String userId;
  final String? categoryId;
  final double amount;
  final int periodMonth;
  final int periodYear;
  final bool isDeleted;
  final DateTime updatedAt;
  final bool pendingSync;
  final DateTime? serverUpdatedAt;

  const Budget({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.amount,
    required this.periodMonth,
    required this.periodYear,
    this.isDeleted = false,
    required this.updatedAt,
    this.pendingSync = true,
    this.serverUpdatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    categoryId,
    amount,
    periodMonth,
    periodYear,
    isDeleted,
    updatedAt,
    pendingSync,
    serverUpdatedAt,
  ];

  Budget copyWith({
    String? id,
    String? userId,
    String? categoryId,
    double? amount,
    int? periodMonth,
    int? periodYear,
    bool? isDeleted,
    DateTime? updatedAt,
    bool? pendingSync,
    DateTime? serverUpdatedAt,
  }) {
    return Budget(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      periodMonth: periodMonth ?? this.periodMonth,
      periodYear: periodYear ?? this.periodYear,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
    );
  }
}
