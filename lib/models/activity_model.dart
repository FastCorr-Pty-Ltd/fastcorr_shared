import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';

enum ActivityType {
  statusChange,
  comment,
  fileUpload,
  driverUpdate,
  paymentUpdate,
  customNote,
}

enum ActivityRole {
  system,
  assignee,
  you,
  driver,
  client,
  admin,
}

class ActivityModel {
  final String id;
  final ActivityType type;
  final String? message;
  final String? createdBy;
  final ActivityRole createdByRole;
  final Timestamp createdAt;
  final Map<String, dynamic>? data;

  ActivityModel({
    required this.id,
    required this.type,
    this.message,
    required this.createdBy,
    required this.createdByRole,
    required this.createdAt,
    this.data,
  });

  factory ActivityModel.fromSnapshot(DocumentSnapshot snapshot) {
    final map = snapshot.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return ActivityModel(
      id: snapshot.id,
      type: ActivityType.values.byName(map['type'].toString()),
      createdByRole: ActivityRole.values.byName(map['createdByRole'].toString()),
      message: map['message'] as String?,
      createdBy: map['createdBy'] as String?,
      createdAt: processedTimestamp(map['createdAt']) ?? Timestamp.now(),
      data: map['data'] != null ? Map<String, dynamic>.from(map['data']) : null,
    );
  }

  factory ActivityModel.fromJson(Map<String, dynamic> json, [String? id]) {
    return ActivityModel(
      id: (json['id'] ?? id ?? '').toString(),
      type: ActivityType.values.byName(json['type'].toString()),
      createdByRole: ActivityRole.values.byName(json['createdByRole'].toString()),
      message: json['message'] as String?,
      createdBy: json['createdBy'] as String?,
      createdAt: processedTimestamp(json['createdAt']) ?? Timestamp.now(),
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'message': message,
      'createdBy': createdBy,
      'createdByRole': createdByRole.name,
      'createdAt': createdAt.toDate().toIso8601String(),
      'data': data,
    };
  }
}
