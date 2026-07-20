class TaxonomyNode {
  final int? id;
  final TaxonomyType taxonomyType;
  final String name;
  final int? parentId;
  final String? description;
  final String? icon;
  final String? color;
  final int sortOrder;
  final List<TaxonomyNode> children;
  final String? fullPath;
  final int? directRecipeCount;
  final int? totalRecipeCount;

  const TaxonomyNode({
    this.id,
    this.taxonomyType = TaxonomyType.unspecified,
    required this.name,
    this.parentId,
    this.description,
    this.icon,
    this.color,
    this.sortOrder = 0,
    this.children = const [],
    this.fullPath,
    this.directRecipeCount,
    this.totalRecipeCount,
  });

  TaxonomyNode copyWith({
    int? id,
    TaxonomyType? taxonomyType,
    String? name,
    int? parentId,
    bool clearParentId = false,
    String? description,
    String? icon,
    String? color,
    int? sortOrder,
    List<TaxonomyNode>? children,
    String? fullPath,
    int? directRecipeCount,
    int? totalRecipeCount,
  }) {
    return TaxonomyNode(
      id: id ?? this.id,
      taxonomyType: taxonomyType ?? this.taxonomyType,
      name: name ?? this.name,
      parentId: clearParentId ? null : (parentId ?? this.parentId),
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      children: children ?? this.children,
      fullPath: fullPath ?? this.fullPath,
      directRecipeCount: directRecipeCount ?? this.directRecipeCount,
      totalRecipeCount: totalRecipeCount ?? this.totalRecipeCount,
    );
  }

  /// Display name with optional path context.
  String get displayName => fullPath ?? name;

  @override
  String toString() => 'TaxonomyNode($id, $name, type=$taxonomyType)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaxonomyNode &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

enum TaxonomyType {
  unspecified,
  category,
  ingredient,
  tag;

  String get label {
    switch (this) {
      case TaxonomyType.category:
        return 'Category';
      case TaxonomyType.ingredient:
        return 'Ingredient';
      case TaxonomyType.tag:
        return 'Tag';
      case TaxonomyType.unspecified:
        return 'Unspecified';
    }
  }
}

enum DeleteTaxonomyStrategy {
  unspecified,
  reparent,
  cascade;
}
