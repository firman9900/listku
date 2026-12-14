import 'package:listku/utils/app_constants.dart';

class ShoppingItem {
  final int? id;
  final int listId;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final int estimatedPrice;
  final int actualPrice;
  final bool isBought;

  const ShoppingItem({
    this.id,
    required this.listId,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.estimatedPrice,
    this.actualPrice = 0,
    this.isBought = false,
  });

  int get estimatedSubtotal => (quantity * estimatedPrice).round();

  int get actualSubtotal => (quantity * actualPrice).round();

  String get formattedQuantity => AppConstants.formatQuantity(quantity);

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map['id'] as int?,
      listId: map['list_id'] as int,
      name: map['name'] as String,
      category: map['category'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      estimatedPrice: map['estimated_price'] as int,
      actualPrice: map['actual_price'] as int,
      isBought: (map['is_bought'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'list_id': listId,
      'name': name,
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'estimated_price': estimatedPrice,
      'actual_price': actualPrice,
      'is_bought': isBought ? 1 : 0,
    };
  }

  ShoppingItem copyWith({
    int? id,
    int? listId,
    String? name,
    String? category,
    double? quantity,
    String? unit,
    int? estimatedPrice,
    int? actualPrice,
    bool? isBought,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      actualPrice: actualPrice ?? this.actualPrice,
      isBought: isBought ?? this.isBought,
    );
  }
}