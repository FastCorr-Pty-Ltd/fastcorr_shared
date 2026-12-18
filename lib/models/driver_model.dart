import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/payment_acc_model.dart';
import 'package:fastcorr_shared/utils/utils.dart';

class DriverModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final PaymentAccModel? paymentAcc;
  final String? profilePic;
  final String licence;
  final String vehicleModel;
  final String vehiclePlate;
  final int totalTrips;
  final int? earningsBalance; // Stored as cents (minor amount)
  final String? fcmToken;
  final String officeId;
  final bool isEngaged, isOnline;
  final GeoPoint? currentLocation;
  final Timestamp? lastClockIn, lastClockOut;

  DriverModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.paymentAcc,
    this.profilePic,
    required this.licence,
    required this.vehicleModel,
    required this.vehiclePlate,
    required this.totalTrips,
    this.officeId = '',
    this.isEngaged = false,
    this.isOnline = false,
    this.earningsBalance,
    this.fcmToken,
    this.currentLocation,
    this.lastClockIn,
    this.lastClockOut,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      paymentAcc: json['paymentAcc'] != null
          ? PaymentAccModel.fromJson(
              Map<String, dynamic>.from(json['paymentAcc']),
            )
          : null,
      profilePic: json['profilePic'],
      vehicleModel: json['vehicleModel'] ?? '',
      vehiclePlate: json['vehiclePlate'] ?? '',
      totalTrips: (json['totalTrips'] as num?)?.toInt() ?? 0,
      licence: json['licence'] ?? '',
      officeId: json['officeId'] ?? '',
      fcmToken: json['fcmToken'] ?? '',
      isEngaged: json['isEngaged'] == true,
      isOnline: json['isOnline'] == true,
      earningsBalance: (json['earningsBalance'] as num?)?.toInt(),
      currentLocation: json['currentLocation'] != null
          ? processedGeoPoint(json['currentLocation'])
          : null,
      lastClockIn: json['lastClockIn'] != null
          ? processedTimestamp(json['lastClockIn'])
          : null,
      lastClockOut: json['lastClockOut'] != null
          ? processedTimestamp(json['lastClockOut'])
          : null,
    );
  }

  factory DriverModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return DriverModel(
      id: data['id'] ?? snap.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      paymentAcc: data['paymentAcc'] != null
          ? PaymentAccModel.fromJson(
              Map<String, dynamic>.from(data['paymentAcc']),
            )
          : null,
      profilePic: data['profilePic'],
      vehicleModel: data['vehicleModel'] ?? '',
      vehiclePlate: data['vehiclePlate'] ?? '',
      totalTrips: (data['totalTrips'] as num?)?.toInt() ?? 0,
      licence: data['licence'] ?? '',
      officeId: data['officeId'] ?? '',
      fcmToken: data['fcmToken'] ?? '',
      isEngaged: data['isEngaged'] == true,
      isOnline: data['isOnline'] == true,
      earningsBalance: (data['earningsBalance'] as num?)?.toInt(),
      currentLocation: data['currentLocation'] != null
          ? processedGeoPoint(data['currentLocation'])
          : null,
      lastClockIn: data['lastClockIn'] != null
          ? processedTimestamp(data['lastClockIn'])
          : null,
      lastClockOut: data['lastClockOut'] != null
          ? processedTimestamp(data['lastClockOut'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'paymentAcc': paymentAcc?.toJson(),
      'profilePic': profilePic,
      'vehicleModel': vehicleModel,
      'vehiclePlate': vehiclePlate,
      'totalTrips': totalTrips,
      'licence': licence,
      'officeId': officeId,
      'fcmToken': fcmToken,
      'isEngaged': isEngaged,
      'isOnline': isOnline,
      'earningsBalance': earningsBalance,
      'currentLocation': currentLocation != null
          ? {
              'latitude': currentLocation!.latitude,
              'longitude': currentLocation!.longitude,
            }
          : null,
      'lastClockIn': lastClockIn?.toDate().toIso8601String(),
      'lastClockOut': lastClockOut?.toDate().toIso8601String(),
    };
  }

  DriverModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    PaymentAccModel? paymentAcc,
    PaymentAccModel? paymentAccount,
    String? profilePic,
    String? vehicleModel,
    String? vehiclePlate,
    int? totalTrips,
    int? earningsBalance,
    String? licence,
    String? officeId,
    String? fcmToken,
    bool? isEngaged,
    bool? isOnline,
    GeoPoint? currentLocation,
    Timestamp? lastClockIn,
    Timestamp? lastClockOut,
  }) =>
      DriverModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        paymentAcc: paymentAcc ?? paymentAccount ?? this.paymentAcc,
        profilePic: profilePic ?? this.profilePic,
        vehicleModel: vehicleModel ?? this.vehicleModel,
        vehiclePlate: vehiclePlate ?? this.vehiclePlate,
        totalTrips: totalTrips ?? this.totalTrips,
        earningsBalance: earningsBalance ?? this.earningsBalance,
        licence: licence ?? this.licence,
        officeId: officeId ?? this.officeId,
        fcmToken: fcmToken ?? this.fcmToken,
        isEngaged: isEngaged ?? this.isEngaged,
        isOnline: isOnline ?? this.isOnline,
        currentLocation: currentLocation ?? this.currentLocation,
        lastClockIn: lastClockIn ?? this.lastClockIn,
        lastClockOut: lastClockOut ?? this.lastClockOut,
      );
}

class OnlineModel {
  final bool isOnline;
  final Timestamp lastUpdated;

  OnlineModel({
    required this.isOnline,
    required this.lastUpdated,
  });

  factory OnlineModel.fromJson(Map<String, dynamic> json) {
    return OnlineModel(
      isOnline: json['isOnline'] == true,
      lastUpdated: processedTimestamp(json['lastUpdated']) ?? Timestamp.now(),
    );
  }

  factory OnlineModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return OnlineModel(
      isOnline: data['isOnline'] == true,
      lastUpdated: processedTimestamp(data['lastUpdated']) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isOnline': isOnline,
      'lastUpdated': lastUpdated,
    };
  }
}

class EngagedModel {
  final bool isEngaged;
  final Timestamp lastUpdated;

  EngagedModel({
    required this.isEngaged,
    required this.lastUpdated,
  });

  factory EngagedModel.fromJson(Map<String, dynamic> json) {
    return EngagedModel(
      isEngaged: json['isEngaged'] == true,
      lastUpdated: processedTimestamp(json['lastUpdated']) ?? Timestamp.now(),
    );
  }

  factory EngagedModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return EngagedModel(
      isEngaged: data['isEngaged'] == true,
      lastUpdated: processedTimestamp(data['lastUpdated']) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isEngaged': isEngaged,
      'lastUpdated': lastUpdated,
    };
  }
}
