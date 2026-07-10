import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final String id;
  final double amount;
  final String type; // 'income' | 'expense'
  final String? categoryId;
  final String accountId;
  final String? notes;
  final String? receiptImagePath;
  final DateTime transactionDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final DateTime? deletedAt;
  final bool pendingSync;

  const Transaction({
    required this.id,
    required this.amount,
    required this.type,
    this.categoryId,
    required this.accountId,
    this.notes,
    this.receiptImagePath,
    required this.transactionDate,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
    this.deletedAt,
    this.pendingSync = true,
  });

  @override
  List<Object?> get props => [
    id,
    amount,
    type,
    categoryId,
    accountId,
    notes,
    receiptImagePath,
    transactionDate,
    createdAt,
    updatedAt,
    isDeleted,
    deletedAt,
    pendingSync,
  ];

  Transaction copyWith({
    String? id,
    double? amount,
    String? type,
    String? categoryId,
    String? accountId,
    String? notes,
    String? receiptImagePath,
    DateTime? transactionDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    DateTime? deletedAt,
    bool? pendingSync,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      notes: notes ?? this.notes,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
      transactionDate: transactionDate ?? this.transactionDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }
}
