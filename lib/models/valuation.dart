import 'property.dart';

/// What the model returns. Keep these fields when you plug in the real model.
class PredictionResult {
  const PredictionResult({
    required this.price,
    required this.low,
    required this.high,
    required this.confidence,
    required this.pricePerMarla,
    required this.areaAvgPerMarla,
    required this.modelName,
    this.isPlaceholder = false,
  });

  final double price, low, high, confidence, pricePerMarla, areaAvgPerMarla;
  final String modelName;
  final bool isPlaceholder;

  double get vsAreaPct => areaAvgPerMarla <= 0 ? 0 : (pricePerMarla / areaAvgPerMarla - 1) * 100;

  Map<String, dynamic> toJson() => {
        'price': price,
        'low': low,
        'high': high,
        'confidence': confidence,
        'pricePerMarla': pricePerMarla,
        'areaAvgPerMarla': areaAvgPerMarla,
        'modelName': modelName,
        'isPlaceholder': isPlaceholder,
      };

  factory PredictionResult.fromJson(Map<String, dynamic> j) => PredictionResult(
        price: (j['price'] as num).toDouble(),
        low: (j['low'] as num).toDouble(),
        high: (j['high'] as num).toDouble(),
        confidence: (j['confidence'] as num).toDouble(),
        pricePerMarla: (j['pricePerMarla'] as num).toDouble(),
        areaAvgPerMarla: (j['areaAvgPerMarla'] as num).toDouble(),
        modelName: (j['modelName'] ?? 'model') as String,
        isPlaceholder: (j['isPlaceholder'] ?? false) as bool,
      );
}

class ValuationRecord {
  ValuationRecord({
    required this.id,
    required this.input,
    required this.result,
    required this.createdAt,
    this.saved = false,
  });

  final String id;
  final PropertyInput input;
  final PredictionResult result;
  final DateTime createdAt;
  bool saved;

  Map<String, dynamic> toJson() => {
        'id': id,
        'input': input.toJson(),
        'result': result.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'saved': saved,
      };

  factory ValuationRecord.fromJson(Map<String, dynamic> j) => ValuationRecord(
        id: j['id'] as String,
        input: PropertyInput.fromJson(j['input'] as Map<String, dynamic>),
        result: PredictionResult.fromJson(j['result'] as Map<String, dynamic>),
        createdAt: DateTime.parse(j['createdAt'] as String),
        saved: (j['saved'] ?? false) as bool,
      );
}
