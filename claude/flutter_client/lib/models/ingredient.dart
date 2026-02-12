import 'taxonomy_node.dart';

class Ingredient {
  final String id;
  final String name;
  final String category;
  final List<TaxonomyNode> ingredientTaxonomies;
  final Map<String, String>? properties;
  final List<String>? substitutes;

  // Convenience getters
  String? get description => properties?['description'];
  List<String>? get substitutions => substitutes;
  final double? densityGMl;
  final double? proteinContent;
  final double? fatContent;
  final double? moistureContent;
  final String? glutenLevel;
  final List<String>? commonUnits;

  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    this.ingredientTaxonomies = const [],
    this.properties,
    this.substitutes,
    this.densityGMl,
    this.proteinContent,
    this.fatContent,
    this.moistureContent,
    this.glutenLevel,
    this.commonUnits,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      ingredientTaxonomies: const [],
      properties: json['properties'] != null
          ? Map<String, String>.from(json['properties'] as Map)
          : null,
      substitutes: json['substitutes'] != null
          ? List<String>.from(json['substitutes'] as List)
          : null,
      densityGMl: (json['densityGMl'] as num?)?.toDouble(),
      proteinContent: (json['proteinContent'] as num?)?.toDouble(),
      fatContent: (json['fatContent'] as num?)?.toDouble(),
      moistureContent: (json['moistureContent'] as num?)?.toDouble(),
      glutenLevel: json['glutenLevel'] as String?,
      commonUnits: json['commonUnits'] != null
          ? List<String>.from(json['commonUnits'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'ingredientTaxonomies':
          ingredientTaxonomies.map((t) => t.name).toList(growable: false),
      'properties': properties,
      'substitutes': substitutes,
      'densityGMl': densityGMl,
      'proteinContent': proteinContent,
      'fatContent': fatContent,
      'moistureContent': moistureContent,
      'glutenLevel': glutenLevel,
      'commonUnits': commonUnits,
    };
  }

  Ingredient copyWith({
    String? id,
    String? name,
    String? category,
    List<TaxonomyNode>? ingredientTaxonomies,
    Map<String, String>? properties,
    List<String>? substitutes,
    double? densityGMl,
    double? proteinContent,
    double? fatContent,
    double? moistureContent,
    String? glutenLevel,
    List<String>? commonUnits,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      ingredientTaxonomies: ingredientTaxonomies ?? this.ingredientTaxonomies,
      properties: properties ?? this.properties,
      substitutes: substitutes ?? this.substitutes,
      densityGMl: densityGMl ?? this.densityGMl,
      proteinContent: proteinContent ?? this.proteinContent,
      fatContent: fatContent ?? this.fatContent,
      moistureContent: moistureContent ?? this.moistureContent,
      glutenLevel: glutenLevel ?? this.glutenLevel,
      commonUnits: commonUnits ?? this.commonUnits,
    );
  }
}

// Sample mock data for development
final List<Ingredient> mockIngredients = [
  const Ingredient(
    id: 'ing-1',
    name: 'Bread Flour',
    category: 'Flour',
    properties: {'protein': '12-14%', 'type': 'hard wheat'},
    substitutes: ['All-purpose flour', 'High-gluten flour'],
    densityGMl: 0.55,
    proteinContent: 13.0,
    glutenLevel: 'high',
    commonUnits: ['g', 'kg', 'cups'],
  ),
  const Ingredient(
    id: 'ing-2',
    name: 'All-Purpose Flour',
    category: 'Flour',
    properties: {'protein': '10-12%', 'type': 'blend'},
    substitutes: ['Bread flour', 'Cake flour'],
    densityGMl: 0.53,
    proteinContent: 11.0,
    glutenLevel: 'medium',
    commonUnits: ['g', 'kg', 'cups'],
  ),
  const Ingredient(
    id: 'ing-3',
    name: 'Unsalted Butter',
    category: 'Dairy',
    properties: {'fat': '82%', 'water': '16%'},
    substitutes: ['Margarine', 'Coconut oil'],
    densityGMl: 0.91,
    fatContent: 82.0,
    moistureContent: 16.0,
    commonUnits: ['g', 'kg', 'tbsp', 'cups'],
  ),
  const Ingredient(
    id: 'ing-4',
    name: 'Granulated Sugar',
    category: 'Sweetener',
    properties: {'type': 'sucrose'},
    substitutes: ['Caster sugar', 'Brown sugar'],
    densityGMl: 0.85,
    commonUnits: ['g', 'kg', 'cups', 'tbsp'],
  ),
  const Ingredient(
    id: 'ing-5',
    name: 'Eggs',
    category: 'Dairy',
    properties: {'weight_each': '~50g', 'type': 'large'},
    substitutes: ['Flax eggs', 'Aquafaba'],
    proteinContent: 13.0,
    fatContent: 11.0,
    commonUnits: ['pc', 'g'],
  ),
  const Ingredient(
    id: 'ing-6',
    name: 'Dark Chocolate (70%)',
    category: 'Chocolate',
    properties: {'cocoa': '70%', 'sugar': '~30%'},
    substitutes: ['Semisweet chocolate', 'Cocoa powder + butter'],
    densityGMl: 1.32,
    fatContent: 42.0,
    commonUnits: ['g', 'kg', 'oz'],
  ),
  const Ingredient(
    id: 'ing-7',
    name: 'Whole Milk',
    category: 'Dairy',
    properties: {'fat': '3.25%'},
    substitutes: ['2% milk', 'Oat milk', 'Almond milk'],
    densityGMl: 1.03,
    fatContent: 3.25,
    commonUnits: ['ml', 'L', 'cups'],
  ),
  const Ingredient(
    id: 'ing-8',
    name: 'Instant Yeast',
    category: 'Leavening',
    properties: {'type': 'osmotolerant'},
    substitutes: ['Active dry yeast (use 25% more)', 'Fresh yeast (use 3x)'],
    commonUnits: ['g', 'tsp'],
  ),
  const Ingredient(
    id: 'ing-9',
    name: 'Salt',
    category: 'Seasoning',
    properties: {'type': 'fine table salt'},
    substitutes: ['Sea salt', 'Kosher salt (use more by volume)'],
    densityGMl: 1.22,
    commonUnits: ['g', 'tsp', 'pinch'],
  ),
  const Ingredient(
    id: 'ing-10',
    name: 'Cream Cheese',
    category: 'Dairy',
    properties: {'fat': '33%'},
    substitutes: ['Mascarpone', 'Neufchatel'],
    densityGMl: 1.07,
    fatContent: 33.0,
    commonUnits: ['g', 'oz', 'tbsp'],
  ),
];
