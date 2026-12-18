import 'package:cloud_firestore/cloud_firestore.dart';

class SurchargeModel {
  final String? surchargeId;
  final String chargeTitle;
  final String description;
  final int adHoc; // Stored as cents/minor value

  SurchargeModel({
    this.surchargeId,
    required this.chargeTitle,
    required this.description,
    required this.adHoc,
  });

  SurchargeModel copyWith({
    String? surchargeId,
    String? chargeTitle,
    String? description,
    int? adHoc,
  }) {
    return SurchargeModel(
      surchargeId: surchargeId ?? this.surchargeId,
      chargeTitle: chargeTitle ?? this.chargeTitle,
      description: description ?? this.description,
      adHoc: adHoc ?? this.adHoc,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chargeTitle': chargeTitle,
      'description': description,
      'adHoc': adHoc,
    };
  }

  factory SurchargeModel.fromJson(Map<String, dynamic> map) {
    return SurchargeModel(
      chargeTitle: map['chargeTitle'] ?? '',
      description: map['description'] ?? '',
      adHoc: map['adHoc']?.toInt() ?? 0,
    );
  }

  factory SurchargeModel.fromSnapshot(DocumentSnapshot snap) {
    return SurchargeModel(
      surchargeId: snap.id,
      chargeTitle: snap['chargeTitle']?.toString() ?? '',
      description: snap['description']?.toString() ?? '',
      adHoc: snap['adHoc']?.toInt() ?? 0,
    );
  }
}
