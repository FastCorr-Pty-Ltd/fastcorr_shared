import 'package:cloud_firestore/cloud_firestore.dart';

class MessengerServiceModel {
  final String category;
  final String serviceName;
  final int? adHoc; // Stored as cents/minor value

  const MessengerServiceModel({
    required this.category,
    required this.serviceName,
    this.adHoc,
  });

  factory MessengerServiceModel.fromJson(Map<String, dynamic> json) {
    return MessengerServiceModel(
      category: json['category'] ?? '',
      serviceName: json['serviceName'] ?? '',
      adHoc: json['adhoc'],
    );
  }

  factory MessengerServiceModel.fromSnapshot(DocumentSnapshot snap) {
    return MessengerServiceModel(
      category: snap['category'],
      serviceName: snap['serviceName'],
      adHoc: snap['adhoc'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'serviceName': serviceName,
      'adhoc': adHoc,
    };
  }
}

final List<String> categories = [
  "DELIVERY SERVICES",
  "LITIGATION SERVICES",
  "MASTER SERVICES",
  // "SUBSCRIPTION SERVICES",
];

final List<MessengerServiceModel> msngerServices = [
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery services',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delviery Deeds Office',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery to Bank Panel',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery to a Sheriff Office',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery to a Master of the High Court',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery to Law Firm',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery to Advocate Chambers',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Delivery Services',
      serviceName: 'Delivery to listed Government Department',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Apply for Court Date (UPLOAD DIGITAL COPY)',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName:
          'Apply for Court Date and then Serve and (UPLOAD DIGITAL COPY)',
      adHoc: 13500), // R135.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName:
          'Apply for Court Date and then Serve, File and (UPLOAD DIGITAL COPY)',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName:
          'Apply for Court Date then Serve, Paginate, Set Down and Return',
      adHoc: 40800), // R408.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Application for Default Judgment (Index and paginate @180)',
      adHoc: 32860), // R328.60 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Follow up on Default Judgment (waiting time)',
      adHoc: 18500), // R185.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'File only and uload digital copy',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Issue at court & upload digital copy',
      adHoc: 18500), // R185.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Issue deliver to Sheriff & return my copy',
      adHoc: 20000), // R200.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Issue at court, serve & return my copy',
      adHoc: 17000), // R170.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Issue at court, serve, file & return my copy',
      adHoc: 29000), // R290.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Issue, Set Down & Return my copy',
      adHoc: 29000), // R290.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Issue, Set Down, Serve & Return my copy',
      adHoc: 29000), // R290.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Index, Paginate & Return',
      adHoc: 36000), // R360.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Serve & file & return my copy',
      adHoc: 13500), // R135.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Serve only and return my copy',
      adHoc: 8500), // R85.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Serve, Serve & Return',
      adHoc: 17000), // R170.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Serve, Serve & File & Return my copy',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Serve, Serve, Serve & Return my copy',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Serve, File, Index and Paginate, Set Down & Return',
      adHoc: 43500), // R435.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Uplift court file, Set Down & Return',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Uplift court file & return copies (copy fees not included)',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Upliftt Court File & Set Down or (Obtain date) & Return',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Upliftt Court Order & Annexure & Return',
      adHoc: 25500), // R255.00 in cents
  MessengerServiceModel(
      category: 'Litigation Services',
      serviceName: 'Upliftt Court Order & Issue Writ',
      adHoc: 25500), // R255.00 in cents
];

/// Whether the catalogue title implies the customer must receive documents back
/// (Return-copy surcharge should apply). Matches common messenger litigation phrasing.
bool messengerServiceImpliesReturnCopy(String serviceName) {
  final s = serviceName.toLowerCase();
  return s.contains('return my copy') || s.contains('return copies');
}
