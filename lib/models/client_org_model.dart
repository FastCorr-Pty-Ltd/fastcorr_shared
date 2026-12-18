import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';

class ClientOrgModel {
  final String regNumber;
  final String name;
  final String address;
  final GeoPoint? location;
  final String? logoUrl;
  final Timestamp createdAt;
  final int? credits; // Stored as cents/minor value

  ClientOrgModel({
    required this.regNumber,
    required this.name,
    required this.address,
    this.logoUrl,
    this.location,
    this.credits,
    required this.createdAt,
  });

  factory ClientOrgModel.fromJson(Map<String, dynamic> json) {
    return ClientOrgModel(
      regNumber: (json['regNumber'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      logoUrl: json['logoUrl'],
      credits: (json['credits'] as num?)?.toInt(),
      location: processedGeoPoint(json['location']),
      createdAt: processedTimestamp(json['createdAt']) ?? Timestamp.now(),
    );
  }

  factory ClientOrgModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return ClientOrgModel(
      regNumber: snap.id,
      name: (data['name'] ?? data['regNumber'] ?? '').toString(),
      address: (data['address'] ?? '').toString(),
      location: processedGeoPoint(data['location']),
      logoUrl: data['logoUrl'],
      credits: (data['credits'] as num?)?.toInt(),
      createdAt: processedTimestamp(data['createdAt']) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'regNumber': regNumber,
      'name': name,
      'address': address,
      'logoUrl': logoUrl,
      'credits': credits,
      'createdAt': createdAt.toDate().toIso8601String(),
      'location': location != null
          ? {'latitude': location!.latitude, 'longitude': location!.longitude}
          : null,
    };
  }

  ClientOrgModel copyWith({
    String? regNumber,
    String? name,
    String? address,
    String? logoUrl,
    GeoPoint? location,
    int? credits,
    Timestamp? createdAt,
  }) {
    return ClientOrgModel(
      regNumber: regNumber ?? this.regNumber,
      name: name ?? this.name,
      address: address ?? this.address,
      logoUrl: logoUrl ?? this.logoUrl,
      credits: credits ?? this.credits,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
