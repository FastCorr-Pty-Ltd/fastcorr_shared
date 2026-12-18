import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';

class OfficeModel {
  final String officeId;
  final String officeName;
  final String address;
  final String city;
  final String state;
  final String country;
  final String phoneNumber;
  final String email;
  final String? website;
  final String? managerId;
  final String? managerName;

  /// Filing court this office is tied to (jurisdiction routing).
  final String? courtId;
  final int totalStaff;
  final int activeStaff;
  final List<String> staffIds; // Reference array for staff
  final List<String> correspondentIds;
  final bool isActive;
  final Map<String, dynamic>? settings;
  final Timestamp createdAt;
  final Timestamp? updatedAt;
  final GeoPoint? location;

  OfficeModel({
    required this.officeId,
    required this.officeName,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.phoneNumber,
    required this.email,
    this.website,
    this.managerId,
    this.managerName,
    this.courtId,
    this.totalStaff = 0,
    this.activeStaff = 0,
    this.staffIds = const [],
    this.correspondentIds = const [],
    this.isActive = true,
    this.settings,
    required this.createdAt,
    this.updatedAt,
    this.location,
  });

  factory OfficeModel.fromJson(Map<String, dynamic> json) {
    return OfficeModel(
      officeId: json['officeId'],
      officeName: json['officeName'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      website: json['website'],
      managerId: json['managerId'],
      managerName: json['managerName'],
      courtId: json['courtId'] as String?,
      totalStaff: json['totalStaff'] ?? 0,
      activeStaff: json['activeStaff'] ?? 0,
      staffIds:
          json['staffIds'] != null ? List<String>.from(json['staffIds']) : [],
      correspondentIds: json['correspondentIds'] != null
          ? List<String>.from(json['correspondentIds'])
          : [],
      isActive: json['isActive'] ?? true,
      settings: json['settings'],
      createdAt: processedTimestamp(json['createdAt'])!,
      updatedAt: json['updatedAt'] != null
          ? processedTimestamp(json['updatedAt'])
          : null,
      location: json['location'],
    );
  }

  static OfficeModel fromSnapshot(DocumentSnapshot snapshot) {
    final json = snapshot.data() as Map<String, dynamic>;
    return OfficeModel.fromJson(json);
  }

  Map<String, dynamic> toJson() {
    return {
      'officeId': officeId,
      'officeName': officeName,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'phoneNumber': phoneNumber,
      'email': email,
      'website': website,
      'managerId': managerId,
      'managerName': managerName,
      'courtId': courtId,
      'totalStaff': totalStaff,
      'activeStaff': activeStaff,
      'staffIds': staffIds,
      'correspondentIds': correspondentIds,
      'isActive': isActive,
      'settings': settings,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'location': location,
    };
  }

  OfficeModel copyWith({
    String? officeId,
    String? officeName,
    String? address,
    String? city,
    String? state,
    String? country,
    String? phoneNumber,
    String? email,
    String? website,
    String? managerId,
    String? managerName,
    String? courtId,
    int? totalStaff,
    int? activeStaff,
    List<String>? staffIds,
    List<String>? correspondentIds,
    bool? isActive,
    Map<String, dynamic>? settings,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    GeoPoint? location,
  }) {
    return OfficeModel(
      officeId: officeId ?? this.officeId,
      officeName: officeName ?? this.officeName,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      managerId: managerId ?? this.managerId,
      managerName: managerName ?? this.managerName,
      courtId: courtId ?? this.courtId,
      totalStaff: totalStaff ?? this.totalStaff,
      activeStaff: activeStaff ?? this.activeStaff,
      staffIds: staffIds ?? this.staffIds,
      correspondentIds: correspondentIds ?? this.correspondentIds,
      isActive: isActive ?? this.isActive,
      settings: settings ?? this.settings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      location: location ?? this.location,
    );
  }

  // Helper methods
  String get fullAddress => '$address, $city, $state, $country';
  double get staffUtilizationRate =>
      totalStaff > 0 ? activeStaff / totalStaff : 0.0;
  bool get hasManager => managerId != null && managerName != null;
}
