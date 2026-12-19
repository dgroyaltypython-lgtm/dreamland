class PropertyDocument {
  const PropertyDocument({required this.id, required this.name, required this.accessPrice});

  final int id;
  final String name;
  final String accessPrice;

  factory PropertyDocument.fromJson(Map<String, dynamic> json) => PropertyDocument(
        id: _asInt(json['id']),
        name: (json['name'] ?? 'Property document').toString(),
        accessPrice: (json['access_price'] ?? '0').toString(),
      );
}

class PropertyListing {
  const PropertyListing({
    required this.id,
    required this.slug,
    required this.title,
    required this.category,
    required this.categoryLabel,
    required this.district,
    required this.taluka,
    required this.village,
    required this.location,
    required this.area,
    required this.areaUnit,
    required this.price,
    required this.negotiable,
    required this.image,
    required this.url,
    this.description = '',
    this.highlights = const [],
    this.roadAccess = '',
    this.waterAvailable = false,
    this.electricityAvailable = false,
    this.documents = const [],
  });

  final int id;
  final String slug;
  final String title;
  final String category;
  final String categoryLabel;
  final String district;
  final String taluka;
  final String village;
  final String location;
  final String area;
  final String areaUnit;
  final String price;
  final bool negotiable;
  final String? image;
  final String url;
  final String description;
  final List<String> highlights;
  final String roadAccess;
  final bool waterAvailable;
  final bool electricityAvailable;
  final List<PropertyDocument> documents;

  factory PropertyListing.fromJson(Map<String, dynamic> json) {
    final rawHighlights = json['highlights'];
    final rawDocuments = json['documents'];
    return PropertyListing(
      id: _asInt(json['id']),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? 'Konkan property').toString(),
      category: (json['category'] ?? '').toString(),
      categoryLabel: (json['category_label'] ?? '').toString(),
      district: (json['district'] ?? '').toString(),
      taluka: (json['taluka'] ?? '').toString(),
      village: (json['village'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      areaUnit: (json['area_unit'] ?? 'guntha').toString(),
      price: (json['price'] ?? '0').toString(),
      negotiable: json['negotiable'] == true,
      image: json['image']?.toString(),
      url: (json['url'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      highlights: rawHighlights is List
          ? rawHighlights.map((item) => item.toString()).toList()
          : const [],
      roadAccess: (json['road_access'] ?? '').toString(),
      waterAvailable: json['water_available'] == true,
      electricityAvailable: json['electricity_available'] == true,
      documents: rawDocuments is List
          ? rawDocuments
              .whereType<Map>()
              .map((item) => PropertyDocument.fromJson(Map<String, dynamic>.from(item)))
              .toList()
          : const [],
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String formatRupees(String raw) {
  final value = double.tryParse(raw.replaceAll(',', '').trim()) ?? 0;
  if (value >= 10000000) return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
  if (value >= 100000) return '₹${(value / 100000).toStringAsFixed(2)} L';
  final rounded = value.round().toString();
  if (rounded.length <= 3) return '₹$rounded';
  final lastThree = rounded.substring(rounded.length - 3);
  var head = rounded.substring(0, rounded.length - 3);
  final groups = <String>[];
  while (head.length > 2) {
    groups.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) groups.insert(0, head);
  return '₹${groups.join(',')},$lastThree';
}

String areaUnitLabel(String locale, String unit) {
  const labels = <String, Map<String, String>>{
    'sqft': {'en': 'sq. ft.', 'mr': 'चौ. फूट', 'hi': 'वर्ग फुट'},
    'sqm': {'en': 'sq. m.', 'mr': 'चौ. मी.', 'hi': 'वर्ग मीटर'},
    'guntha': {'en': 'Guntha', 'mr': 'गुंठे', 'hi': 'गुंठा'},
    'acre': {'en': 'Acre', 'mr': 'एकर', 'hi': 'एकड़'},
    'hectare': {'en': 'Hectare', 'mr': 'हेक्टर', 'hi': 'हेक्टेयर'},
  };
  return labels[unit]?[locale] ?? labels[unit]?['en'] ?? unit;
}
