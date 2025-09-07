// lib/models/bnb.dart
class BNB {
  final int id;
  final String name;
  final String location;
  final double pricePerNight;
  final bool availability;
  final DateTime createdAt;
  final DateTime updatedAt;

  BNB({
    required this.id,
    required this.name,
    required this.location,
    required this.pricePerNight,
    required this.availability,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BNB.fromJson(Map<String, dynamic> json) {
    return BNB(
      id: json['id'],
      name: json['name'],
      location: json['location'],
      pricePerNight: double.parse(json['price_per_night'].toString()),
      availability: json['availability'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'price_per_night': pricePerNight,
      'availability': availability,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get availabilityStatus => availability ? 'Available' : 'Not Available';
  String get formattedPrice => '\$${pricePerNight.toStringAsFixed(2)}';
}
