import 'package:equatable/equatable.dart';

/// A saved delivery address for the current user.
class Address extends Equatable {
  const Address({
    required this.id,
    required this.label,
    required this.line1,
    required this.city,
    required this.pincode,
    required this.lat,
    required this.lng,
    this.line2,
    this.isDefault = false,
  });

  final String id;
  final String label; // e.g. "Home", "Work"
  final String line1;
  final String? line2;
  final String city;
  final String pincode;
  final double lat;
  final double lng;
  final bool isDefault;

  String get formatted => <String>[line1, ?line2, city, pincode]
      .where((s) => s.isNotEmpty)
      .join(', ');

  Address copyWith({
    String? label,
    String? line1,
    String? line2,
    String? city,
    String? pincode,
    double? lat,
    double? lng,
    bool? isDefault,
  }) {
    return Address(
      id: id,
      label: label ?? this.label,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        label: json['label'] as String,
        line1: json['line1'] as String,
        line2: json['line2'] as String?,
        city: json['city'] as String,
        pincode: json['pincode'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        isDefault: json['isDefault'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'line1': line1,
        'line2': line2,
        'city': city,
        'pincode': pincode,
        'lat': lat,
        'lng': lng,
        'isDefault': isDefault,
      };

  @override
  List<Object?> get props => [id, label, line1, line2, city, pincode, lat, lng, isDefault];
}
