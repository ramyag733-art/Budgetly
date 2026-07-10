import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  final String id;
  final String userId;
  final String name;
  final double targetAmount;
  final DateTime? targetDate;
  final String iconKey;
  final String colorKey;
  final String status; // 'active' | 'completed'
  final bool isDeleted;
  final DateTime updatedAt;
  final bool pendingSync;
  final DateTime? serverUpdatedAt;

  const Goal({
    required this.id,
    required this.userId,
    required this.name,
    required this.targetAmount,
    this.targetDate,
    required this.iconKey,
    required this.colorKey,
    this.status = 'active',
    this.isDeleted = false,
    required this.updatedAt,
    this.pendingSync = true,
    this.serverUpdatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    targetAmount,
    targetDate,
    iconKey,
    colorKey,
    status,
    isDeleted,
    updatedAt,
    pendingSync,
    serverUpdatedAt,
  ];

  Goal copyWith({
    String? id,
    String? userId,
    String? name,
    double? targetAmount,
    DateTime? targetDate,
    String? iconKey,
    String? colorKey,
    String? status,
    bool? isDeleted,
    DateTime? updatedAt,
    bool? pendingSync,
    DateTime? serverUpdatedAt,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      targetDate: targetDate ?? this.targetDate,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      status: status ?? this.status,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
    );
  }
}
