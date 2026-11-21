import '../core/format.dart';

enum AreaUnit { marla, kanal }

extension AreaUnitX on AreaUnit {
  String get label => this == AreaUnit.marla ? 'Marla' : 'Kanal';
  double get toMarla => this == AreaUnit.marla ? 1 : 20;
}

/// Everything the model needs to value a property.
class PropertyInput {
  const PropertyInput({
    required this.city,
    required this.area,
    required this.type,
    required this.bedrooms,
    required this.bathrooms,
    required this.size,
    required this.unit,
  });

  final String city, area, type;
  final int bedrooms, bathrooms;
  final double size;
  final AreaUnit unit;

  double get marla => size * unit.toMarla;
  String get sizeLabel => '${formatSize(size)} ${unit.label}';
  String get summary => type == 'Plot'
      ? '$type · $sizeLabel'
      : '$type · $sizeLabel · $bedrooms bed · $bathrooms bath';

  /// This JSON is also the request contract for a future remote model API.
  Map<String, dynamic> toJson() => {
        'city': city,
        'area': area,
        'type': type,
        'bedrooms': bedrooms,
        'bathrooms': bathrooms,
        'size': size,
        'unit': unit.name,
        'marla': marla,
      };

  factory PropertyInput.fromJson(Map<String, dynamic> j) => PropertyInput(
        city: j['city'] as String,
        area: j['area'] as String,
        type: j['type'] as String,
        bedrooms: (j['bedrooms'] as num).toInt(),
        bathrooms: (j['bathrooms'] as num).toInt(),
        size: (j['size'] as num).toDouble(),
        unit: j['unit'] == 'kanal' ? AreaUnit.kanal : AreaUnit.marla,
      );
}

class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.city,
    required this.area,
    required this.type,
    required this.price,
    required this.bedrooms,
    required this.bathrooms,
    required this.marla,
    required this.seller,
    required this.phone,
    this.imageVariant = 0,
  });

  final String id, title, city, area, type, seller, phone;
  final double price, marla;
  final int bedrooms, bathrooms, imageVariant;

  String get location => '$area, $city';

  PropertyInput toInput() => PropertyInput(
        city: city,
        area: area,
        type: type,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        size: marla,
        unit: AreaUnit.marla,
      );
}

enum PriceVerdict { fair, below, above }

PriceVerdict verdictFor(double listed, double estimate) {
  final d = (listed - estimate) / estimate;
  if (d.abs() <= 0.07) return PriceVerdict.fair;
  return d < 0 ? PriceVerdict.below : PriceVerdict.above;
}
