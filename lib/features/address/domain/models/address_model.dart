class AddressModel {
  int? id;
  String? addressType;
  String? contactPersonNumber;
  String? address;
  String? latitude;
  String? longitude;
  String? createdAt;
  String? updatedAt;
  int? userId;
  String? method;
  String? contactPersonName;
  String? streetNumber;
  String? floorNumber;
  String? houseNumber;
  String? apartmentName;
  String? towerBlock;
  String? areaLocality;
  String? landmark;
  String? gateNumber;
  String? pinCode;
  String? deliveryInstructions;

  AddressModel(
      {this.id,
      this.addressType,
      this.contactPersonNumber,
      this.address,
      this.latitude,
      this.longitude,
      this.createdAt,
      this.updatedAt,
      this.userId,
      this.method,
      this.contactPersonName,
      this.streetNumber,
      this.floorNumber,
      this.houseNumber,
      this.apartmentName,
      this.towerBlock,
      this.areaLocality,
      this.landmark,
      this.gateNumber,
      this.pinCode,
      this.deliveryInstructions,
      });

  AddressModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    addressType = json['address_type'];
    contactPersonNumber = json['contact_person_number'];
    address = json['address'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    userId = json['user_id'];
    method = json['_method'];
    contactPersonName = json['contact_person_name'];
    streetNumber = json['road'];
    floorNumber = json['floor'];
    houseNumber = json['house'];
    apartmentName = json['apartment_name'];
    towerBlock = json['tower_block'];
    areaLocality = json['area_locality'];
    landmark = json['landmark'];
    gateNumber = json['gate_number'];
    pinCode = json['pin_code'];
    deliveryInstructions = json['delivery_instructions'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['address_type'] = addressType;
    data['contact_person_number'] = contactPersonNumber;
    data['address'] = address;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['user_id'] = userId;
    data['_method'] = method;
    data['contact_person_name'] = contactPersonName;
    data['road'] = streetNumber;
    data['floor'] = floorNumber;
    data['house'] = houseNumber;
    data['apartment_name'] = apartmentName;
    data['tower_block'] = towerBlock;
    data['area_locality'] = areaLocality;
    data['landmark'] = landmark;
    data['gate_number'] = gateNumber;
    data['pin_code'] = pinCode;
    data['delivery_instructions'] = deliveryInstructions;
    return data;
  }

  /// Extracts only matching components (road, area/locality, pinCode) from a
  /// Google Maps formatted address string without polluting House/Apartment/Floor.
  static ({String street, String area, String pinCode}) parseFormattedAddress(String? formatted) {
    if (formatted == null || formatted.trim().isEmpty) {
      return (street: '', area: '', pinCode: '');
    }

    String pinCode = '';
    final pinMatch = RegExp(r'\b\d{6}\b').firstMatch(formatted);
    if (pinMatch != null) {
      pinCode = pinMatch.group(0) ?? '';
    }

    final rawParts = formatted
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final plusCodeRegex = RegExp(r'^[A-Z0-9]{4,8}\+[A-Z0-9]{2,4}$', caseSensitive: false);
    final doorNumberOnlyRegex = RegExp(r'^[\d\-\/A-Za-z]{1,14}$');
    final roadKeywordRegex = RegExp(r'\b(rd|road|st|street|ln|lane|marg|ave|avenue|colony|cross|main|nagar rd)\b', caseSensitive: false);

    // Strip trailing Country and State+PIN segments
    final filtered = <String>[];
    for (int i = 0; i < rawParts.length; i++) {
      final part = rawParts[i];
      if (part.toLowerCase() == 'india') continue;
      if (pinCode.isNotEmpty && part.contains(pinCode)) {
        final withoutPin = part.replaceAll(pinCode, '').trim();
        if (withoutPin.isEmpty) continue;
        // Skip pure state name right before India when PIN was attached
        if (i >= rawParts.length - 2) continue;
      }
      if (plusCodeRegex.hasMatch(part)) continue;
      filtered.add(part);
    }

    String street = '';
    String area = '';

    for (final part in filtered) {
      if (street.isEmpty && roadKeywordRegex.hasMatch(part) && !doorNumberOnlyRegex.hasMatch(part)) {
        street = part;
      }
    }

    // Area / Locality: pick the locality segment before the city (if >= 2 segments remain, second-last; else last)
    final areaCandidates = filtered.where((p) => p != street && !RegExp(r'^\d+[\-\/]').hasMatch(p)).toList();
    if (areaCandidates.length >= 2) {
      area = areaCandidates[areaCandidates.length - 2];
    } else if (areaCandidates.isNotEmpty) {
      area = areaCandidates.first;
    }

    return (street: street, area: area, pinCode: pinCode);
  }
}
