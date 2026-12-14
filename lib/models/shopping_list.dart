class ShoppingList {
  final int? id;
  final String name;
  final DateTime createdAt;
  final String status; // 'active' atau 'completed'

  const ShoppingList({
    this.id,
    required this.name,
    required this.createdAt,
    this.status = 'active',
  });

  bool get isCompleted => status == 'completed';

  factory ShoppingList.fromMap(Map<String, dynamic> map) {
    return ShoppingList(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      status: map['status'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'created_at': createdAt.toIso8601String(),
      'status': status,
    };
  }

  ShoppingList copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    String? status,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}