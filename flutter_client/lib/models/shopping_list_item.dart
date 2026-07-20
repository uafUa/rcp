/// Tracks where a shopping list ingredient originates from (recipe chain).
class ShoppingListSource {
  final String recipeId;
  final String recipeName;
  final double amount;
  final String? parentRecipeId;
  final String? parentRecipeName;

  const ShoppingListSource({
    required this.recipeId,
    required this.recipeName,
    required this.amount,
    this.parentRecipeId,
    this.parentRecipeName,
  });

  factory ShoppingListSource.fromJson(Map<String, dynamic> json) {
    return ShoppingListSource(
      recipeId: json['recipeId'] as String,
      recipeName: json['recipeName'] as String,
      amount: (json['amount'] as num).toDouble(),
      parentRecipeId: json['parentRecipeId'] as String?,
      parentRecipeName: json['parentRecipeName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipeId': recipeId,
      'recipeName': recipeName,
      'amount': amount,
      'parentRecipeId': parentRecipeId,
      'parentRecipeName': parentRecipeName,
    };
  }
}

/// A consolidated shopping list item with source tracking.
class ShoppingListItem {
  final String id;
  final String ingredientName;
  final double amount;
  final String unit;
  final bool isPurchased;
  final List<ShoppingListSource> sources;

  const ShoppingListItem({
    required this.id,
    required this.ingredientName,
    required this.amount,
    required this.unit,
    this.isPurchased = false,
    this.sources = const [],
  });

  ShoppingListItem copyWith({
    String? id,
    String? ingredientName,
    double? amount,
    String? unit,
    bool? isPurchased,
    List<ShoppingListSource>? sources,
  }) {
    return ShoppingListItem(
      id: id ?? this.id,
      ingredientName: ingredientName ?? this.ingredientName,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      isPurchased: isPurchased ?? this.isPurchased,
      sources: sources ?? this.sources,
    );
  }

  factory ShoppingListItem.fromJson(Map<String, dynamic> json) {
    return ShoppingListItem(
      id: json['id'] as String,
      ingredientName: json['ingredientName'] as String,
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'] as String,
      isPurchased: json['isPurchased'] as bool? ?? false,
      sources: (json['sources'] as List?)
              ?.map((s) => ShoppingListSource.fromJson(s as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ingredientName': ingredientName,
      'amount': amount,
      'unit': unit,
      'isPurchased': isPurchased,
      'sources': sources.map((s) => s.toJson()).toList(),
    };
  }
}
