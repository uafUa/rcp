import 'measurement_unit.dart';
import 'taxonomy_node.dart';

class Recipe {
  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String totalTime;
  final String yield;
  final List<String> tags;
  final String description;
  final List<RecipeIngredient> ingredients;
  final List<RecipeIngredientSet> ingredientSets;
  final List<String> instructions;
  final String? notes;
  final String imageUrl;
  final int? prepTimeMinutes;
  final int? bakeTimeMinutes;
  final int? bakeTemperature;
  final int? servings;
  final int? primaryPhotoId;
  final String? originalFormId;
  final List<TaxonomyNode> categories;
  final List<TaxonomyNode> taxonomyTags;
  final String? importMetadataJson;
  final List<RecipeOriginalMedia> originalMedia;

  // Convenience getters
  String? get photoUrl => imageUrl;
  int get prepTime => prepTimeMinutes ?? 0;
  int get bakeTime => bakeTimeMinutes ?? 0;
  int get bakeTemp => bakeTemperature ?? 180;

  /// Primary category name from taxonomy, falling back to legacy field.
  String get primaryCategory {
    if (categories.isNotEmpty) return categories.first.name;
    return category;
  }

  /// All tag names, preferring taxonomy tags over legacy.
  List<String> get allTagNames {
    if (taxonomyTags.isNotEmpty) {
      return taxonomyTags.map((t) => t.name).toList();
    }
    return tags;
  }

  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.totalTime,
    required this.yield,
    required this.tags,
    required this.description,
    required this.ingredients,
    this.ingredientSets = const [],
    required this.instructions,
    this.notes,
    required this.imageUrl,
    this.prepTimeMinutes,
    this.bakeTimeMinutes,
    this.bakeTemperature,
    this.servings,
    this.primaryPhotoId,
    this.originalFormId,
    this.categories = const [],
    this.taxonomyTags = const [],
    this.importMetadataJson,
    this.originalMedia = const [],
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      totalTime: json['totalTime'] as String,
      yield: json['yield'] as String,
      tags: List<String>.from(json['tags'] as List),
      description: json['description'] as String,
      ingredients: (json['ingredients'] as List)
          .map((i) => RecipeIngredient.fromJson(i as Map<String, dynamic>))
          .toList(),
      ingredientSets: json['ingredientSets'] != null
          ? (json['ingredientSets'] as List)
              .map((s) =>
                  RecipeIngredientSet.fromJson(s as Map<String, dynamic>))
              .toList()
          : [],
      instructions: List<String>.from(json['instructions'] as List),
      notes: json['notes'] as String?,
      imageUrl: json['imageUrl'] as String,
      prepTimeMinutes: json['prepTimeMinutes'] as int?,
      bakeTimeMinutes: json['bakeTimeMinutes'] as int?,
      bakeTemperature: json['bakeTemperature'] as int?,
      servings: json['servings'] as int?,
      primaryPhotoId: json['primaryPhotoId'] as int?,
      originalFormId: json['originalFormId'] as String?,
      importMetadataJson: json['importMetadataJson'] as String?,
      originalMedia: json['originalMedia'] != null
          ? (json['originalMedia'] as List)
              .map((m) =>
                  RecipeOriginalMedia.fromJson(m as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'difficulty': difficulty,
      'totalTime': totalTime,
      'yield': yield,
      'tags': tags,
      'description': description,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'ingredientSets': ingredientSets.map((s) => s.toJson()).toList(),
      'instructions': instructions,
      'notes': notes,
      'imageUrl': imageUrl,
      'prepTimeMinutes': prepTimeMinutes,
      'bakeTimeMinutes': bakeTimeMinutes,
      'bakeTemperature': bakeTemperature,
      'servings': servings,
      'primaryPhotoId': primaryPhotoId,
      'originalFormId': originalFormId,
      'importMetadataJson': importMetadataJson,
      'originalMedia': originalMedia.map((m) => m.toJson()).toList(),
    };
  }

  Recipe copyWith({
    String? id,
    String? title,
    String? category,
    String? difficulty,
    String? totalTime,
    String? yield,
    List<String>? tags,
    String? description,
    List<RecipeIngredient>? ingredients,
    List<RecipeIngredientSet>? ingredientSets,
    List<String>? instructions,
    String? notes,
    String? imageUrl,
    int? prepTimeMinutes,
    int? bakeTimeMinutes,
    int? bakeTemperature,
    int? servings,
    int? primaryPhotoId,
    String? originalFormId,
    List<TaxonomyNode>? categories,
    List<TaxonomyNode>? taxonomyTags,
    String? importMetadataJson,
    List<RecipeOriginalMedia>? originalMedia,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      totalTime: totalTime ?? this.totalTime,
      yield: yield ?? this.yield,
      tags: tags ?? this.tags,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      ingredientSets: ingredientSets ?? this.ingredientSets,
      instructions: instructions ?? this.instructions,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      bakeTimeMinutes: bakeTimeMinutes ?? this.bakeTimeMinutes,
      bakeTemperature: bakeTemperature ?? this.bakeTemperature,
      servings: servings ?? this.servings,
      primaryPhotoId: primaryPhotoId ?? this.primaryPhotoId,
      originalFormId: originalFormId ?? this.originalFormId,
      categories: categories ?? this.categories,
      taxonomyTags: taxonomyTags ?? this.taxonomyTags,
      importMetadataJson: importMetadataJson ?? this.importMetadataJson,
      originalMedia: originalMedia ?? this.originalMedia,
    );
  }
}

class RecipeOriginalMedia {
  final int? id;
  final String mediaType;
  final String? sourcePath;
  final String? sourceUrl;
  final String? sourceTitle;
  final String? description;
  final int? importedPhotoId;
  final String? createdAt;

  const RecipeOriginalMedia({
    this.id,
    required this.mediaType,
    this.sourcePath,
    this.sourceUrl,
    this.sourceTitle,
    this.description,
    this.importedPhotoId,
    this.createdAt,
  });

  factory RecipeOriginalMedia.fromJson(Map<String, dynamic> json) {
    return RecipeOriginalMedia(
      id: json['id'] as int?,
      mediaType: json['mediaType'] as String,
      sourcePath: json['sourcePath'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      sourceTitle: json['sourceTitle'] as String?,
      description: json['description'] as String?,
      importedPhotoId: json['importedPhotoId'] as int?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mediaType': mediaType,
      'sourcePath': sourcePath,
      'sourceUrl': sourceUrl,
      'sourceTitle': sourceTitle,
      'description': description,
      'importedPhotoId': importedPhotoId,
      'createdAt': createdAt,
    };
  }
}

class RecipeIngredient {
  final String name;
  final dynamic amount; // Can be int, double, or string
  final String unit;
  final String? preparation;
  final int? masterIngredientId;
  final String? notes;
  final int? unitId;
  final MeasurementUnit? measurementUnit;
  final bool isSubRecipe;
  final String? subRecipeId;
  final String? subRecipeName;
  final int? subRecipeServings;

  // Convenience getter
  double get quantity {
    if (amount is num) return (amount as num).toDouble();
    return double.tryParse(amount.toString()) ?? 0.0;
  }

  const RecipeIngredient({
    required this.name,
    required this.amount,
    required this.unit,
    this.preparation,
    this.masterIngredientId,
    this.notes,
    this.unitId,
    this.measurementUnit,
    this.isSubRecipe = false,
    this.subRecipeId,
    this.subRecipeName,
    this.subRecipeServings,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name'] as String,
      amount: json['amount'],
      unit: json['unit'] as String,
      preparation: json['preparation'] as String?,
      masterIngredientId: json['masterIngredientId'] as int?,
      notes: json['notes'] as String?,
      unitId: json['unitId'] as int?,
      measurementUnit: json['measurementUnit'] != null
          ? MeasurementUnit.fromJson(
              json['measurementUnit'] as Map<String, dynamic>)
          : null,
      isSubRecipe: json['isSubRecipe'] as bool? ?? false,
      subRecipeId: json['subRecipeId'] as String?,
      subRecipeName: json['subRecipeName'] as String?,
      subRecipeServings: json['subRecipeServings'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'unit': unit,
      'preparation': preparation,
      'masterIngredientId': masterIngredientId,
      'notes': notes,
      'unitId': unitId,
      'measurementUnit': measurementUnit?.toJson(),
      'isSubRecipe': isSubRecipe,
      'subRecipeId': subRecipeId,
      'subRecipeName': subRecipeName,
      'subRecipeServings': subRecipeServings,
    };
  }

  /// Return amount scaled by a factor.
  RecipeIngredient scaled(double factor) {
    final num numericAmount;
    if (amount is num) {
      numericAmount = (amount as num) * factor;
    } else {
      numericAmount = (double.tryParse(amount.toString()) ?? 0) * factor;
    }
    return RecipeIngredient(
      name: name,
      amount: numericAmount,
      unit: unit,
      preparation: preparation,
      masterIngredientId: masterIngredientId,
      notes: notes,
      unitId: unitId,
      measurementUnit: measurementUnit,
      isSubRecipe: isSubRecipe,
      subRecipeId: subRecipeId,
      subRecipeName: subRecipeName,
      subRecipeServings: subRecipeServings,
    );
  }

  String get displayAmount {
    if (amount is int) return amount.toString();
    if (amount is double) {
      if (amount == (amount as double).roundToDouble()) {
        return (amount as double).toInt().toString();
      }
      return (amount as double).toStringAsFixed(1);
    }
    return amount.toString();
  }
}

class RecipeIngredientSet {
  final int? id;
  final String? name;
  final List<RecipeIngredient> ingredients;

  const RecipeIngredientSet({
    this.id,
    this.name,
    required this.ingredients,
  });

  factory RecipeIngredientSet.fromJson(Map<String, dynamic> json) {
    return RecipeIngredientSet(
      id: json['id'] as int?,
      name: json['name'] as String?,
      ingredients: (json['ingredients'] as List)
          .map((i) => RecipeIngredient.fromJson(i as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
    };
  }
}

// Sample mock data for development
final List<Recipe> mockRecipes = [
  const Recipe(
    id: 'rec-1',
    title: 'Classic Sourdough Bread',
    category: 'bread',
    difficulty: 'Advanced',
    totalTime: '24 hours',
    yield: '1 loaf',
    tags: ['sourdough', 'artisan', 'fermented'],
    description: 'A crusty, tangy sourdough with an open crumb structure.',
    ingredients: [
      RecipeIngredient(name: 'Bread flour', amount: 500, unit: 'g'),
      RecipeIngredient(name: 'Water', amount: 350, unit: 'ml'),
      RecipeIngredient(
        name: 'Sourdough starter',
        amount: 100,
        unit: 'g',
        preparation: 'active and bubbly',
      ),
      RecipeIngredient(name: 'Salt', amount: 10, unit: 'g'),
    ],
    instructions: [
      'Mix flour, water, and sourdough starter in a large bowl.',
      'Let rest for 30 minutes (autolyse).',
      'Add salt and mix thoroughly.',
      'Perform stretch and folds every 30 minutes for 2 hours.',
      'Bulk fermentation for 4-6 hours at room temperature.',
      'Shape into a boule and place in banneton.',
      'Proof overnight in refrigerator.',
      'Preheat oven to 230°C with Dutch oven inside.',
      'Score the dough and bake covered for 30 minutes.',
      'Bake uncovered for 15 minutes until deep golden.',
    ],
    notes: 'Ensure your starter is active and bubbly before beginning.',
    imageUrl:
        'https://images.unsplash.com/photo-1585478259715-876acc5be8eb?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 60,
    bakeTimeMinutes: 45,
    bakeTemperature: 230,
    servings: 8,
    originalFormId: 'form-5',
  ),
  const Recipe(
    id: 'rec-2',
    title: 'French Croissants',
    category: 'pastry',
    difficulty: 'Advanced',
    totalTime: '12 hours',
    yield: '12 croissants',
    tags: ['laminated', 'french', 'butter'],
    description:
        'Flaky, buttery croissants with a golden crust and honeycomb interior.',
    ingredients: [
      RecipeIngredient(name: 'All-purpose flour', amount: 500, unit: 'g'),
      RecipeIngredient(name: 'Sugar', amount: 80, unit: 'g'),
      RecipeIngredient(name: 'Salt', amount: 10, unit: 'g'),
      RecipeIngredient(name: 'Instant yeast', amount: 10, unit: 'g'),
      RecipeIngredient(name: 'Whole milk', amount: 300, unit: 'ml'),
      RecipeIngredient(name: 'Unsalted butter (dough)', amount: 30, unit: 'g'),
      RecipeIngredient(
        name: 'Unsalted butter (lamination)',
        amount: 280,
        unit: 'g',
        preparation: 'cold, shaped into a rectangle',
      ),
      RecipeIngredient(
          name: 'Egg', amount: 1, unit: 'pc', preparation: 'for egg wash'),
    ],
    instructions: [
      'Mix flour, sugar, salt, yeast, milk, and 30g butter to form dough.',
      'Knead for 10 minutes until smooth. Refrigerate 1 hour.',
      'Pound butter block into a 15x15cm rectangle.',
      'Roll dough into a rectangle, enclose butter, and perform 3 book folds.',
      'Refrigerate 30 min between each fold.',
      'Roll out final dough to 5mm thick, cut triangles, and shape croissants.',
      'Proof at room temperature for 2 hours until doubled.',
      'Brush with egg wash.',
      'Bake at 200°C for 15-18 minutes until deep golden.',
    ],
    notes: 'Keep butter cold throughout the lamination process.',
    imageUrl:
        'https://images.unsplash.com/photo-1555507036-ab1f4038024a?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 180,
    bakeTimeMinutes: 18,
    bakeTemperature: 200,
    servings: 12,
    originalFormId: 'form-8',
  ),
  const Recipe(
    id: 'rec-3',
    title: 'Chocolate Lava Cake',
    category: 'dessert',
    difficulty: 'Intermediate',
    totalTime: '30 min',
    yield: '4 servings',
    tags: ['chocolate', 'quick', 'impressive'],
    description:
        'Rich individual chocolate cakes with a molten center, ready in 30 minutes.',
    ingredients: [
      RecipeIngredient(name: 'Dark chocolate (70%)', amount: 200, unit: 'g'),
      RecipeIngredient(name: 'Unsalted butter', amount: 100, unit: 'g'),
      RecipeIngredient(name: 'Eggs', amount: 3, unit: 'pc'),
      RecipeIngredient(name: 'Egg yolks', amount: 3, unit: 'pc'),
      RecipeIngredient(name: 'Sugar', amount: 50, unit: 'g'),
      RecipeIngredient(name: 'All-purpose flour', amount: 30, unit: 'g'),
    ],
    instructions: [
      'Preheat oven to 220°C. Butter and flour 4 ramekins.',
      'Melt chocolate and butter together. Let cool slightly.',
      'Whisk eggs, yolks, and sugar until thick and pale.',
      'Fold in chocolate mixture, then flour.',
      'Divide among ramekins.',
      'Bake for 12-14 minutes until edges are set but center jiggles.',
      'Let rest 1 minute, then invert onto plates. Serve immediately.',
    ],
    imageUrl:
        'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 15,
    bakeTimeMinutes: 14,
    bakeTemperature: 220,
    servings: 4,
    originalFormId: 'form-1',
  ),
  const Recipe(
    id: 'rec-4',
    title: 'Classic Victoria Sponge',
    category: 'cake',
    difficulty: 'Beginner',
    totalTime: '1 hour',
    yield: '1 cake (8 slices)',
    tags: ['british', 'classic', 'afternoon tea'],
    description:
        'A light and fluffy sponge cake filled with jam and cream, perfect for afternoon tea.',
    ingredients: [
      RecipeIngredient(name: 'Self-raising flour', amount: 225, unit: 'g'),
      RecipeIngredient(name: 'Caster sugar', amount: 225, unit: 'g'),
      RecipeIngredient(
          name: 'Unsalted butter',
          amount: 225,
          unit: 'g',
          preparation: 'softened'),
      RecipeIngredient(name: 'Eggs', amount: 4, unit: 'pc'),
      RecipeIngredient(name: 'Vanilla extract', amount: 1, unit: 'tsp'),
      RecipeIngredient(name: 'Strawberry jam', amount: 150, unit: 'g'),
      RecipeIngredient(name: 'Whipped cream', amount: 200, unit: 'ml'),
    ],
    instructions: [
      'Preheat oven to 180°C. Grease and line two 20cm round cake tins.',
      'Cream butter and sugar until light and fluffy.',
      'Beat in eggs one at a time, adding a tablespoon of flour with each.',
      'Fold in remaining flour and vanilla.',
      'Divide between prepared tins and level the tops.',
      'Bake for 20-25 minutes until golden and springy.',
      'Cool in tins for 10 minutes, then turn out onto a wire rack.',
      'Spread jam on one layer, pipe or spread cream, then sandwich together.',
      'Dust with icing sugar before serving.',
    ],
    imageUrl:
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 20,
    bakeTimeMinutes: 25,
    bakeTemperature: 180,
    servings: 8,
    originalFormId: 'form-1',
  ),
  const Recipe(
    id: 'rec-5',
    title: 'Cinnamon Rolls',
    category: 'pastry',
    difficulty: 'Intermediate',
    totalTime: '3 hours',
    yield: '12 rolls',
    tags: ['cinnamon', 'sweet', 'brunch'],
    description: 'Soft, pillowy cinnamon rolls with a cream cheese frosting.',
    ingredients: [
      RecipeIngredient(name: 'All-purpose flour', amount: 600, unit: 'g'),
      RecipeIngredient(name: 'Whole milk', amount: 240, unit: 'ml'),
      RecipeIngredient(name: 'Sugar', amount: 75, unit: 'g'),
      RecipeIngredient(name: 'Unsalted butter', amount: 75, unit: 'g'),
      RecipeIngredient(name: 'Instant yeast', amount: 7, unit: 'g'),
      RecipeIngredient(name: 'Eggs', amount: 2, unit: 'pc'),
      RecipeIngredient(name: 'Salt', amount: 5, unit: 'g'),
      RecipeIngredient(name: 'Cinnamon', amount: 15, unit: 'g'),
      RecipeIngredient(name: 'Brown sugar (filling)', amount: 150, unit: 'g'),
      RecipeIngredient(name: 'Butter (filling)', amount: 60, unit: 'g'),
      RecipeIngredient(name: 'Cream cheese', amount: 115, unit: 'g'),
      RecipeIngredient(name: 'Powdered sugar', amount: 200, unit: 'g'),
    ],
    instructions: [
      'Warm milk and melt butter. Combine with sugar, yeast, eggs, salt, and flour.',
      'Knead for 8 minutes until smooth and elastic.',
      'Let rise for 1 hour until doubled.',
      'Roll dough into a large rectangle.',
      'Spread softened butter, brown sugar, and cinnamon evenly.',
      'Roll tightly into a log and cut into 12 equal pieces.',
      'Place in a greased baking dish. Let rise 30 minutes.',
      'Bake at 180°C for 22-25 minutes.',
      'Mix cream cheese and powdered sugar for frosting. Spread on warm rolls.',
    ],
    imageUrl:
        'https://images.unsplash.com/photo-1509365390695-33aee754301f?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 90,
    bakeTimeMinutes: 25,
    bakeTemperature: 180,
    servings: 12,
    originalFormId: 'form-4',
  ),
  const Recipe(
    id: 'rec-6',
    title: 'Focaccia Bread',
    category: 'bread',
    difficulty: 'Beginner',
    totalTime: '3 hours',
    yield: '1 large sheet',
    tags: ['italian', 'olive oil', 'herbs'],
    description:
        'Crispy, olive oil-rich Italian flatbread with rosemary and flaky sea salt.',
    ingredients: [
      RecipeIngredient(name: 'Bread flour', amount: 500, unit: 'g'),
      RecipeIngredient(name: 'Water', amount: 400, unit: 'ml'),
      RecipeIngredient(name: 'Olive oil', amount: 60, unit: 'ml'),
      RecipeIngredient(name: 'Instant yeast', amount: 7, unit: 'g'),
      RecipeIngredient(name: 'Salt', amount: 10, unit: 'g'),
      RecipeIngredient(name: 'Fresh rosemary', amount: 3, unit: 'sprigs'),
      RecipeIngredient(name: 'Flaky sea salt', amount: 5, unit: 'g'),
    ],
    instructions: [
      'Mix flour, water, yeast, salt, and 2 tbsp olive oil.',
      'Let rise for 1.5 hours until doubled.',
      'Pour remaining oil into a sheet pan. Stretch dough into pan.',
      'Dimple the surface with your fingers.',
      'Top with rosemary and flaky salt.',
      'Let rise 30 minutes.',
      'Bake at 220°C for 20-25 minutes until golden and crispy.',
    ],
    imageUrl:
        'https://images.unsplash.com/photo-1586444248879-bc604bc77345?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 20,
    bakeTimeMinutes: 25,
    bakeTemperature: 220,
    servings: 10,
    originalFormId: 'form-8',
  ),
  // Sub-recipe component: Pastry Cream
  const Recipe(
    id: 'rec-7',
    title: 'Pastry Cream',
    category: 'component',
    difficulty: 'Intermediate',
    totalTime: '20 min',
    yield: 'About 500ml',
    tags: ['component', 'cream', 'vanilla', 'filling'],
    description:
        'Classic vanilla pastry cream (crème pâtissière). A versatile component used in tarts, éclairs, and cakes.',
    ingredients: [
      RecipeIngredient(name: 'Whole Milk', amount: 500, unit: 'ml'),
      RecipeIngredient(name: 'Granulated Sugar', amount: 100, unit: 'g'),
      RecipeIngredient(name: 'Egg Yolks', amount: 4, unit: 'pc'),
      RecipeIngredient(name: 'Cornstarch', amount: 40, unit: 'g'),
      RecipeIngredient(name: 'Unsalted Butter', amount: 30, unit: 'g'),
      RecipeIngredient(name: 'Vanilla Extract', amount: 5, unit: 'ml'),
    ],
    instructions: [
      'Heat milk in a saucepan until it just begins to simmer.',
      'Whisk egg yolks with sugar until pale, then whisk in cornstarch.',
      'Slowly pour hot milk into egg mixture while whisking constantly.',
      'Return mixture to saucepan and cook over medium heat, stirring constantly, until thickened.',
      'Remove from heat, stir in butter and vanilla. Press plastic wrap directly on surface and refrigerate.',
    ],
    imageUrl:
        'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 10,
    bakeTimeMinutes: 5,
    bakeTemperature: 0,
    servings: 4,
  ),
  // Recipe with sub-recipe reference: Fruit Tart
  Recipe(
    id: 'rec-8',
    title: 'Classic Fruit Tart',
    category: 'tart',
    difficulty: 'Advanced',
    totalTime: '2 hours',
    yield: 'One 9-inch tart',
    tags: ['tart', 'fruit', 'pastry', 'dessert'],
    description:
        'Elegant fruit tart with buttery crust, silky pastry cream, and fresh seasonal fruits.',
    ingredients: [
      const RecipeIngredient(name: 'All-Purpose Flour', amount: 250, unit: 'g'),
      const RecipeIngredient(name: 'Unsalted Butter', amount: 125, unit: 'g'),
      const RecipeIngredient(name: 'Powdered Sugar', amount: 75, unit: 'g'),
      const RecipeIngredient(name: 'Large Eggs', amount: 1, unit: 'pc'),
      const RecipeIngredient(name: 'Salt', amount: 2, unit: 'g'),
      const RecipeIngredient(
        name: 'Pastry Cream',
        amount: 1,
        unit: 'batch',
        isSubRecipe: true,
        subRecipeId: 'rec-7',
        subRecipeName: 'Pastry Cream',
        subRecipeServings: 4,
      ),
      const RecipeIngredient(
          name: 'Fresh Strawberries', amount: 200, unit: 'g'),
      const RecipeIngredient(name: 'Fresh Blueberries', amount: 100, unit: 'g'),
      const RecipeIngredient(name: 'Apricot Jam', amount: 60, unit: 'g'),
    ],
    instructions: [
      'Make the tart crust: Mix flour, sugar, and salt. Cut in cold butter until crumbly. Add egg and mix until dough forms.',
      'Wrap dough in plastic and refrigerate for at least 30 minutes.',
      'Roll out dough and press into a 9-inch tart pan. Prick the bottom with a fork.',
      'Blind bake the crust at 375°F for 15 minutes with pie weights, then 10 more minutes without.',
      'Let crust cool completely.',
      'Fill the cooled crust with pastry cream and spread evenly.',
      'Arrange fresh fruits on top in a decorative pattern.',
      'Heat apricot jam and brush over fruits for a glossy finish.',
    ],
    imageUrl:
        'https://images.unsplash.com/photo-1519915028121-7d3463d20b13?auto=format&fit=crop&w=800&q=80',
    prepTimeMinutes: 45,
    bakeTimeMinutes: 25,
    bakeTemperature: 190,
    servings: 8,
    originalFormId: 'form-1',
  ),
];
