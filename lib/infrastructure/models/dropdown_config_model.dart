class DropdownConfigField {
  static const String vehicleTypes = 'vehicleTypes';
  static const String fuelTypes = 'fuelTypes';
  static const String serviceTypes = 'serviceTypes';
  static const String partCategories = 'partCategories';
  static const String manufacturerNames = 'manufacturerNames';
  static const String legacyVendorCategories = 'vendorCategories';

  static const List<String> orderedKeys = <String>[
    vehicleTypes,
    fuelTypes,
    serviceTypes,
    partCategories,
    manufacturerNames,
  ];

  static const Map<String, String> labels = <String, String>{
    vehicleTypes: 'Vehicle types',
    fuelTypes: 'Fuel types',
    serviceTypes: 'Service types',
    partCategories: 'Part categories',
    manufacturerNames: 'Manufacturer names',
  };

  static const Map<String, String> descriptions = <String, String>{
    vehicleTypes: 'Used in job card and billing vehicle details.',
    fuelTypes: 'Used in job card and billing fuel selection.',
    serviceTypes: 'Used in job card work-requested details.',
    partCategories: 'Used in both part and vendor screens.',
    manufacturerNames: 'Used in add/edit part screens.',
  };

  static const Map<String, List<String>> defaults = <String, List<String>>{
    vehicleTypes: <String>['Sedan', 'SUV', 'Hatchback'],
    fuelTypes: <String>['Petrol', 'Diesel', 'Electric'],
    serviceTypes: <String>['General service', 'Repair', 'Inspection'],
    partCategories: <String>[
      'Lubricants',
      'Filters',
      'Brake Parts',
      'Engine Parts',
      'Transmission',
      'Electrical',
      'Air Conditioning',
      'Suspension',
      'Tyres',
      'Battery',
      'Steering',
      'Cooling System',
      'Body Parts',
      'Accessories',
    ],
    manufacturerNames: <String>[
      'Bosch',
      'Castrol',
      'Exide',
      'MRF',
      'Servo (IOC)',
    ],
  };
}

class DropdownConfigModel {
  const DropdownConfigModel({required this.values});

  final Map<String, List<String>> values;

  factory DropdownConfigModel.defaults() {
    return DropdownConfigModel(
      values: DropdownConfigField.defaults.map(
        (String key, List<String> value) =>
            MapEntry<String, List<String>>(key, List<String>.from(value)),
      ),
    );
  }

  factory DropdownConfigModel.fromJson(Map<String, dynamic>? json) {
    final DropdownConfigModel defaults = DropdownConfigModel.defaults();
    if (json == null) {
      return defaults;
    }

    final List<String> legacyVendorCategories = json[DropdownConfigField
                .legacyVendorCategories]
            is List
        ? (json[DropdownConfigField.legacyVendorCategories] as List)
            .map((dynamic item) => item.toString())
            .toList()
        : <String>[];

    final Map<String, List<String>> resolved = <String, List<String>>{};
    for (final String key in DropdownConfigField.orderedKeys) {
      dynamic rawValue = json[key];
      if (key == DropdownConfigField.partCategories &&
          legacyVendorCategories.isNotEmpty) {
        final List<String> currentValues = rawValue is List
            ? rawValue.map((dynamic item) => item.toString()).toList()
            : <String>[];
        rawValue = <String>[...currentValues, ...legacyVendorCategories];
      }
      if (rawValue is List) {
        resolved[key] = _normalizeList(
          rawValue.map((dynamic item) => item.toString()).toList(),
          fallback: defaults.optionsFor(key),
        );
      } else {
        resolved[key] = defaults.optionsFor(key);
      }
    }

    return DropdownConfigModel(values: resolved);
  }

  Map<String, dynamic> toJson() {
    return values.map(
      (String key, List<String> value) =>
          MapEntry<String, dynamic>(key, List<String>.from(value)),
    );
  }

  List<String> optionsFor(String key) {
    return List<String>.from(values[key] ?? <String>[]);
  }

  DropdownConfigModel copyWithOptionList(String key, List<String> items) {
    return DropdownConfigModel(
      values: <String, List<String>>{
        ...values,
        key: _normalizeList(items, fallback: DropdownConfigField.defaults[key]),
      },
    );
  }

  DropdownConfigModel normalized() {
    final Map<String, List<String>> normalizedValues = <String, List<String>>{};
    for (final String key in DropdownConfigField.orderedKeys) {
      normalizedValues[key] = _normalizeList(
        values[key] ?? <String>[],
        fallback: DropdownConfigField.defaults[key],
      );
    }
    return DropdownConfigModel(values: normalizedValues);
  }

  static List<String> _normalizeList(
    List<String> items, {
    List<String>? fallback,
  }) {
    final Set<String> unique = <String>{};
    for (final String item in items) {
      final String trimmed = item.trim();
      if (trimmed.isNotEmpty) {
        unique.add(trimmed);
      }
    }

    final List<String> normalized = unique.toList()..sort();
    if (normalized.isNotEmpty) {
      return normalized;
    }
    return List<String>.from(fallback ?? <String>[]);
  }
}
