class BakingForm {
  final String id;
  final String name;
  final String type; // 'round', 'rectangular', 'loaf', 'bundt', etc.
  final String dimensions;
  final int volumeML;

  // Convenience getters
  String? get shape => type;
  double get volumeMl => volumeML.toDouble();
  final String imageUrl;
  final double? surfaceAreaCm2;
  final double? diameterCm;
  final double? lengthCm;
  final double? widthCm;
  final double? heightCm;
  final bool isStandard;

  const BakingForm({
    required this.id,
    required this.name,
    required this.type,
    required this.dimensions,
    required this.volumeML,
    required this.imageUrl,
    this.surfaceAreaCm2,
    this.diameterCm,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.isStandard = true,
  });

  factory BakingForm.fromJson(Map<String, dynamic> json) {
    return BakingForm(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      dimensions: json['dimensions'] as String,
      volumeML: json['volumeML'] as int,
      imageUrl: json['imageUrl'] as String,
      surfaceAreaCm2: (json['surfaceAreaCm2'] as num?)?.toDouble(),
      diameterCm: (json['diameterCm'] as num?)?.toDouble(),
      lengthCm: (json['lengthCm'] as num?)?.toDouble(),
      widthCm: (json['widthCm'] as num?)?.toDouble(),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      isStandard: json['isStandard'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'dimensions': dimensions,
      'volumeML': volumeML,
      'imageUrl': imageUrl,
      'surfaceAreaCm2': surfaceAreaCm2,
      'diameterCm': diameterCm,
      'lengthCm': lengthCm,
      'widthCm': widthCm,
      'heightCm': heightCm,
      'isStandard': isStandard,
    };
  }

  /// Compute scaling factor from this form to another.
  double scalingFactorTo(BakingForm other) {
    if (volumeML == 0) return 1.0;
    return other.volumeML / volumeML;
  }
}

// Sample mock data for development
final List<BakingForm> mockBakingForms = [
  const BakingForm(
    id: 'form-1',
    name: 'Round 20cm',
    type: 'round',
    dimensions: '20cm diameter x 7cm',
    volumeML: 2200,
    imageUrl: '',
    diameterCm: 20,
    heightCm: 7,
    surfaceAreaCm2: 314,
  ),
  const BakingForm(
    id: 'form-2',
    name: 'Round 24cm',
    type: 'round',
    dimensions: '24cm diameter x 7cm',
    volumeML: 3170,
    imageUrl: '',
    diameterCm: 24,
    heightCm: 7,
    surfaceAreaCm2: 452,
  ),
  const BakingForm(
    id: 'form-3',
    name: 'Round 26cm',
    type: 'round',
    dimensions: '26cm diameter x 7cm',
    volumeML: 3720,
    imageUrl: '',
    diameterCm: 26,
    heightCm: 7,
    surfaceAreaCm2: 531,
  ),
  const BakingForm(
    id: 'form-4',
    name: 'Rectangular 30x20cm',
    type: 'rectangular',
    dimensions: '30cm x 20cm x 5cm',
    volumeML: 3000,
    imageUrl: '',
    lengthCm: 30,
    widthCm: 20,
    heightCm: 5,
    surfaceAreaCm2: 600,
  ),
  const BakingForm(
    id: 'form-5',
    name: 'Loaf Pan Standard',
    type: 'loaf',
    dimensions: '23cm x 13cm x 7cm',
    volumeML: 2100,
    imageUrl: '',
    lengthCm: 23,
    widthCm: 13,
    heightCm: 7,
    surfaceAreaCm2: 299,
  ),
  const BakingForm(
    id: 'form-6',
    name: 'Bundt Pan',
    type: 'bundt',
    dimensions: '25cm diameter x 10cm',
    volumeML: 2400,
    imageUrl: '',
    diameterCm: 25,
    heightCm: 10,
    surfaceAreaCm2: 490,
  ),
  const BakingForm(
    id: 'form-7',
    name: 'Springform 18cm',
    type: 'round',
    dimensions: '18cm diameter x 7cm',
    volumeML: 1780,
    imageUrl: '',
    diameterCm: 18,
    heightCm: 7,
    surfaceAreaCm2: 254,
  ),
  const BakingForm(
    id: 'form-8',
    name: 'Sheet Pan Half',
    type: 'rectangular',
    dimensions: '33cm x 46cm x 2.5cm',
    volumeML: 3795,
    imageUrl: '',
    lengthCm: 46,
    widthCm: 33,
    heightCm: 2.5,
    surfaceAreaCm2: 1518,
  ),
];
