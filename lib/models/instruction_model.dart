import 'package:cloud_firestore/cloud_firestore.dart';

class InstructionModel {
  final String fileName;
  final String? fileUrl;

  InstructionModel({
    required this.fileName,
    this.fileUrl,
  });

  factory InstructionModel.fromJson(Map<String, dynamic> json) {
    return InstructionModel(
      fileName: json['fileName']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString() ?? '',
    );
  }

  factory InstructionModel.fromSnapshot(DocumentSnapshot snap) {
    return InstructionModel(
      fileName: snap['fileName']?.toString() ?? '',
      fileUrl: snap['fileUrl']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'fileUrl': fileUrl,
    };
  }
}
