import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String type; // 'income' | 'expense'
  final String icon;
  final String color;
  final bool isDefault;
  final bool isHidden;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime updatedAt;
  final bool pendingSync;
  final DateTime? serverUpdatedAt;

  const Category({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.isDefault = false,
    this.isHidden = false,
    this.isDeleted = false,
    this.deletedAt,
    required this.updatedAt,
    this.pendingSync = true,
    this.serverUpdatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    type,
    icon,
    color,
    isDefault,
    isHidden,
    isDeleted,
    deletedAt,
    updatedAt,
    pendingSync,
    serverUpdatedAt,
  ];

  Category copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    String? icon,
    String? color,
    bool? isDefault,
    bool? isHidden,
    bool? isDeleted,
    DateTime? deletedAt,
    DateTime? updatedAt,
    bool? pendingSync,
    DateTime? serverUpdatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
      isHidden: isHidden ?? this.isHidden,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pendingSync: pendingSync ?? this.pendingSync,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
    );
  }
}
