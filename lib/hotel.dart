import 'package:cloud_firestore/cloud_firestore.dart';

class Hotel {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String imageUrl;

  const Hotel({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.imageUrl,
  });

  factory Hotel.fromFirestore(String id, Map<String, dynamic> data) {
    final location = data['latitude_longitude'] as GeoPoint;

    return Hotel(
      id: id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      latitude: location.latitude,
      longitude: location.longitude,
      imageUrl: data['imageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'latitude_longitude': GeoPoint(latitude, longitude),
      'imageUrl': imageUrl,
    };
  }
}
