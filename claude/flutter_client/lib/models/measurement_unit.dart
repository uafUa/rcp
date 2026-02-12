/// Physical entity that a measurement unit measures.
enum PhysicalEntity {
  weight,
  volume,
  count,
  length,
  temperature;

  String get displayName {
    switch (this) {
      case PhysicalEntity.weight:
        return 'Weight';
      case PhysicalEntity.volume:
        return 'Volume';
      case PhysicalEntity.count:
        return 'Count';
      case PhysicalEntity.length:
        return 'Length';
      case PhysicalEntity.temperature:
        return 'Temperature';
    }
  }

  static PhysicalEntity fromString(String s) {
    switch (s.toLowerCase()) {
      case 'weight':
        return PhysicalEntity.weight;
      case 'volume':
        return PhysicalEntity.volume;
      case 'count':
        return PhysicalEntity.count;
      case 'length':
        return PhysicalEntity.length;
      case 'temperature':
        return PhysicalEntity.temperature;
      default:
        return PhysicalEntity.count;
    }
  }
}

/// A measurement unit with conversion factor to its base unit.
class MeasurementUnit {
  final int? id;
  final String name;
  final String abbreviation;
  final PhysicalEntity physicalEntity;
  final double toBaseFactor;
  final String? description;
  final bool isBaseUnit;

  const MeasurementUnit({
    this.id,
    required this.name,
    required this.abbreviation,
    required this.physicalEntity,
    required this.toBaseFactor,
    this.description,
    this.isBaseUnit = false,
  });

  factory MeasurementUnit.fromJson(Map<String, dynamic> json) {
    return MeasurementUnit(
      id: json['id'] as int?,
      name: json['name'] as String,
      abbreviation: json['abbreviation'] as String,
      physicalEntity: PhysicalEntity.fromString(json['physicalEntity'] as String),
      toBaseFactor: (json['toBaseFactor'] as num).toDouble(),
      description: json['description'] as String?,
      isBaseUnit: json['isBaseUnit'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'abbreviation': abbreviation,
      'physicalEntity': physicalEntity.name,
      'toBaseFactor': toBaseFactor,
      'description': description,
      'isBaseUnit': isBaseUnit,
    };
  }

  MeasurementUnit copyWith({
    int? id,
    String? name,
    String? abbreviation,
    PhysicalEntity? physicalEntity,
    double? toBaseFactor,
    String? description,
    bool? isBaseUnit,
  }) {
    return MeasurementUnit(
      id: id ?? this.id,
      name: name ?? this.name,
      abbreviation: abbreviation ?? this.abbreviation,
      physicalEntity: physicalEntity ?? this.physicalEntity,
      toBaseFactor: toBaseFactor ?? this.toBaseFactor,
      description: description ?? this.description,
      isBaseUnit: isBaseUnit ?? this.isBaseUnit,
    );
  }

  /// Convert an amount from this unit to the target unit.
  /// Both units must have the same physical entity.
  double convertTo(double amount, MeasurementUnit target) {
    if (physicalEntity != target.physicalEntity) {
      throw ArgumentError(
        'Cannot convert between ${physicalEntity.name} and ${target.physicalEntity.name}',
      );
    }
    if (target.toBaseFactor == 0) return amount;
    return amount * toBaseFactor / target.toBaseFactor;
  }

  /// Format an amount with appropriate precision based on physical entity.
  String formatAmount(double amount) {
    switch (physicalEntity) {
      case PhysicalEntity.weight:
        if (amount > 10) return amount.round().toString();
        return amount.toStringAsFixed(1);
      case PhysicalEntity.volume:
        if (amount > 50) return amount.round().toString();
        return amount.toStringAsFixed(1);
      case PhysicalEntity.count:
        if (amount == amount.roundToDouble()) return amount.toInt().toString();
        return amount.toStringAsFixed(2);
      default:
        return amount.toStringAsFixed(2);
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeasurementUnit &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  /// UI-friendly category string derived from physicalEntity.
  String get category => physicalEntity.displayName;

  /// Measurement system (Metric / Imperial / Universal).
  String get system {
    const imperial = {'oz', 'lb', 'fl oz', 'cup', 'tsp', 'tbsp'};
    const universal = {'pc', 'dozen', 'pinch', 'sprig', 'whole', 'batch'};
    if (imperial.contains(abbreviation)) return 'Imperial';
    if (universal.contains(abbreviation)) return 'Universal';
    return 'Metric';
  }

  @override
  String toString() => '$name ($abbreviation)';
}

// ---------------------------------------------------------------------------
// Mock measurement units matching server seed data
// ---------------------------------------------------------------------------

final List<MeasurementUnit> mockMeasurementUnits = [
  // Weight (base: g = 1.0)
  const MeasurementUnit(id: 1, name: 'gram', abbreviation: 'g', physicalEntity: PhysicalEntity.weight, toBaseFactor: 1.0, description: 'Base weight unit', isBaseUnit: true),
  const MeasurementUnit(id: 2, name: 'kilogram', abbreviation: 'kg', physicalEntity: PhysicalEntity.weight, toBaseFactor: 1000.0),
  const MeasurementUnit(id: 3, name: 'milligram', abbreviation: 'mg', physicalEntity: PhysicalEntity.weight, toBaseFactor: 0.001),
  const MeasurementUnit(id: 4, name: 'ounce', abbreviation: 'oz', physicalEntity: PhysicalEntity.weight, toBaseFactor: 28.3495),
  const MeasurementUnit(id: 5, name: 'pound', abbreviation: 'lb', physicalEntity: PhysicalEntity.weight, toBaseFactor: 453.592),

  // Volume (base: ml = 1.0)
  const MeasurementUnit(id: 6, name: 'milliliter', abbreviation: 'ml', physicalEntity: PhysicalEntity.volume, toBaseFactor: 1.0, description: 'Base volume unit', isBaseUnit: true),
  const MeasurementUnit(id: 7, name: 'liter', abbreviation: 'L', physicalEntity: PhysicalEntity.volume, toBaseFactor: 1000.0),
  const MeasurementUnit(id: 8, name: 'teaspoon', abbreviation: 'tsp', physicalEntity: PhysicalEntity.volume, toBaseFactor: 4.929),
  const MeasurementUnit(id: 9, name: 'tablespoon', abbreviation: 'tbsp', physicalEntity: PhysicalEntity.volume, toBaseFactor: 14.787),
  const MeasurementUnit(id: 10, name: 'cup', abbreviation: 'cup', physicalEntity: PhysicalEntity.volume, toBaseFactor: 236.588),
  const MeasurementUnit(id: 11, name: 'fluid ounce', abbreviation: 'fl oz', physicalEntity: PhysicalEntity.volume, toBaseFactor: 29.5735),
  const MeasurementUnit(id: 12, name: 'deciliter', abbreviation: 'dl', physicalEntity: PhysicalEntity.volume, toBaseFactor: 100.0),

  // Count (base: pc = 1.0)
  const MeasurementUnit(id: 13, name: 'piece', abbreviation: 'pc', physicalEntity: PhysicalEntity.count, toBaseFactor: 1.0, description: 'Base count unit', isBaseUnit: true),
  const MeasurementUnit(id: 14, name: 'dozen', abbreviation: 'dozen', physicalEntity: PhysicalEntity.count, toBaseFactor: 12.0),
  const MeasurementUnit(id: 15, name: 'pinch', abbreviation: 'pinch', physicalEntity: PhysicalEntity.count, toBaseFactor: 1.0, description: 'Small imprecise amount'),
  const MeasurementUnit(id: 16, name: 'sprig', abbreviation: 'sprig', physicalEntity: PhysicalEntity.count, toBaseFactor: 1.0, description: 'A small stem with leaves'),
  const MeasurementUnit(id: 17, name: 'whole', abbreviation: 'whole', physicalEntity: PhysicalEntity.count, toBaseFactor: 1.0, description: 'Whole item (e.g., egg)'),
  const MeasurementUnit(id: 18, name: 'batch', abbreviation: 'batch', physicalEntity: PhysicalEntity.count, toBaseFactor: 1.0, description: 'One full recipe batch'),
];
