import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';
import 'package:intl/intl.dart';

/// Enhanced receipt model for litigation requests with comprehensive information
class ReceiptModel {
  final String id;
  final String serviceName;
  final String orderId;
  final String orgName;
  final String lawyerName;
  final String? fileUrl;
  final Timestamp createdAt;

  // Litigation-specific fields
  final String? caseFileId;
  final String? caseName;
  final String? courtName;
  final String? courtAddress;
  final String? city;
  final String? phase;
  final String? scale;
  final int? instructionCount;
  final int? partyCount;
  final int? totalPages;
  final int? serviceCost; // Bare base service price, in cents.
  final int? extraAddressCost; // Extra-address/dropoff line, in cents.
  final int? driverFare; // Driver fare, in cents.
  final int? urgencySurcharge; // Stored as cents/minor value
  final int? perusalSurcharge; // Stored as cents/minor value
  final int? printingSurcharge; // Stored as cents/minor value
  final int? vat; // Stored as cents/minor value
  final int? totalCost; // Final amount debited (incl VAT), in cents.
  final String? dueDate;
  final String? priority;
  final String? transactionRef;
  final String? paymentMethod;
  final String? pickupAddress;

  // Delivery-specific fields (stored as cents/minor value)
  final int? sameDaySurcharge;
  final int? returnCopySurcharge;
  final int? returnNonDeliverySurcharge;
  final int? localitiesSurcharge;
  final int? weightSurcharge;

  ReceiptModel({
    required this.id,
    required this.serviceName,
    required this.orderId,
    required this.orgName,
    required this.lawyerName,
    this.fileUrl,
    required this.createdAt,
    // Litigation-specific fields
    this.caseFileId,
    this.caseName,
    this.courtName,
    this.courtAddress,
    this.city,
    this.phase,
    this.scale,
    this.instructionCount,
    this.partyCount,
    this.totalPages,
    this.serviceCost,
    this.extraAddressCost,
    this.driverFare,
    this.urgencySurcharge,
    this.perusalSurcharge,
    this.printingSurcharge,
    this.vat,
    this.totalCost,
    this.dueDate,
    this.priority,
    this.transactionRef,
    this.paymentMethod,
    this.pickupAddress,
    // Delivery-specific fields
    this.sameDaySurcharge,
    this.returnCopySurcharge,
    this.returnNonDeliverySurcharge,
    this.localitiesSurcharge,
    this.weightSurcharge,
  });

  factory ReceiptModel.fromJson(Map<String, dynamic> json) {
    return ReceiptModel(
      id: json['id'],
      serviceName: json['serviceName'],
      orderId: json['orderId'],
      orgName: json['orgName'],
      lawyerName: json['lawyerName'],
      fileUrl: json['fileUrl'],
      createdAt: processedTimestamp(json['createdAt'])!,
      // Litigation-specific fields
      caseFileId: json['caseFileId'],
      caseName: json['caseName'],
      courtName: json['courtName'],
      courtAddress: json['courtAddress'],
      city: json['city'],
      phase: json['phase'],
      scale: json['scale'],
      instructionCount: json['instructionCount'],
      partyCount: json['partyCount'],
      totalPages: json['totalPages'],
      serviceCost: json['serviceCost']?.toInt(),
      extraAddressCost: json['extraAddressCost']?.toInt(),
      driverFare: json['driverFare']?.toInt(),
      urgencySurcharge: json['urgencySurcharge']?.toInt(),
      perusalSurcharge: json['perusalSurcharge']?.toInt(),
      printingSurcharge: json['printingSurcharge']?.toInt(),
      vat: json['vat']?.toInt(),
      totalCost: json['totalCost']?.toInt(),
      dueDate: json['dueDate'],
      priority: json['priority'],
      transactionRef: json['transactionRef'],
      paymentMethod: json['paymentMethod'],
      pickupAddress: json['pickupAddress'],
      // Delivery-specific fields
      sameDaySurcharge: json['sameDaySurcharge']?.toInt(),
      returnCopySurcharge: json['returnCopySurcharge']?.toInt(),
      returnNonDeliverySurcharge: json['returnNonDeliverySurcharge']?.toInt(),
      localitiesSurcharge: json['localitiesSurcharge']?.toInt(),
      weightSurcharge: json['weightSurcharge']?.toInt(),
    );
  }

  factory ReceiptModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ReceiptModel.fromJson(data);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'orderId': orderId,
      'orgName': orgName,
      'lawyerName': lawyerName,
      'fileUrl': fileUrl,
      'createdAt': createdAt,
      // Litigation-specific fields
      'caseFileId': caseFileId,
      'caseName': caseName,
      'courtName': courtName,
      'courtAddress': courtAddress,
      'city': city,
      'phase': phase,
      'scale': scale,
      'instructionCount': instructionCount,
      'partyCount': partyCount,
      'totalPages': totalPages,
      'serviceCost': serviceCost,
      'extraAddressCost': extraAddressCost,
      'driverFare': driverFare,
      'urgencySurcharge': urgencySurcharge,
      'perusalSurcharge': perusalSurcharge,
      'printingSurcharge': printingSurcharge,
      'vat': vat,
      'totalCost': totalCost,
      'dueDate': dueDate,
      'priority': priority,
      'transactionRef': transactionRef,
      'paymentMethod': paymentMethod,
      'pickupAddress': pickupAddress,
      // Delivery-specific fields
      'sameDaySurcharge': sameDaySurcharge,
      'returnCopySurcharge': returnCopySurcharge,
      'returnNonDeliverySurcharge': returnNonDeliverySurcharge,
      'localitiesSurcharge': localitiesSurcharge,
      'weightSurcharge': weightSurcharge,
    };
  }

  ReceiptModel copyWith({
    String? id,
    String? serviceName,
    String? orderId,
    String? orgName,
    String? lawyerName,
    String? fileUrl,
    Timestamp? createdAt,
    // Litigation-specific fields
    String? caseFileId,
    String? caseName,
    String? courtName,
    String? courtAddress,
    String? city,
    String? phase,
    String? scale,
    int? instructionCount,
    int? partyCount,
    int? totalPages,
    int? serviceCost,
    int? extraAddressCost,
    int? driverFare,
    int? urgencySurcharge,
    int? perusalSurcharge,
    int? printingSurcharge,
    int? vat,
    int? totalCost,
    String? dueDate,
    String? priority,
    String? transactionRef,
    String? paymentMethod,
    String? pickupAddress,
    // Delivery-specific fields
    int? sameDaySurcharge,
    int? returnCopySurcharge,
    int? returnNonDeliverySurcharge,
    int? localitiesSurcharge,
    int? weightSurcharge,
  }) {
    return ReceiptModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      orderId: orderId ?? this.orderId,
      orgName: orgName ?? this.orgName,
      lawyerName: lawyerName ?? this.lawyerName,
      fileUrl: fileUrl ?? this.fileUrl,
      createdAt: createdAt ?? this.createdAt,
      // Litigation-specific fields
      caseFileId: caseFileId ?? this.caseFileId,
      caseName: caseName ?? this.caseName,
      courtName: courtName ?? this.courtName,
      courtAddress: courtAddress ?? this.courtAddress,
      city: city ?? this.city,
      phase: phase ?? this.phase,
      scale: scale ?? this.scale,
      instructionCount: instructionCount ?? this.instructionCount,
      partyCount: partyCount ?? this.partyCount,
      totalPages: totalPages ?? this.totalPages,
      serviceCost: serviceCost ?? this.serviceCost,
      extraAddressCost: extraAddressCost ?? this.extraAddressCost,
      driverFare: driverFare ?? this.driverFare,
      urgencySurcharge: urgencySurcharge ?? this.urgencySurcharge,
      perusalSurcharge: perusalSurcharge ?? this.perusalSurcharge,
      printingSurcharge: printingSurcharge ?? this.printingSurcharge,
      vat: vat ?? this.vat,
      totalCost: totalCost ?? this.totalCost,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      transactionRef: transactionRef ?? this.transactionRef,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      // Delivery-specific fields
      sameDaySurcharge: sameDaySurcharge ?? this.sameDaySurcharge,
      returnCopySurcharge: returnCopySurcharge ?? this.returnCopySurcharge,
      returnNonDeliverySurcharge:
          returnNonDeliverySurcharge ?? this.returnNonDeliverySurcharge,
      localitiesSurcharge: localitiesSurcharge ?? this.localitiesSurcharge,
      weightSurcharge: weightSurcharge ?? this.weightSurcharge,
    );
  }

  /// Get formatted receipt number
  String get receiptNumber => 'RCP-$orderId';

  /// Get formatted date
  String get formattedDate =>
      DateFormat('dd MMMM yyyy').format(createdAt.toDate());

  /// Get formatted time
  String get formattedTime => DateFormat('HH:mm a').format(createdAt.toDate());

  /// Check if this is a litigation receipt
  bool get isLitigationReceipt => caseFileId != null;

  /// Get service type description
  String get serviceTypeDescription {
    if (isLitigationReceipt) {
      return 'Litigation Service - Phase $phase';
    }
    return serviceName;
  }

  /// Sum of every surcharge line on the receipt (in cents).
  ///
  /// Includes both litigation-specific (urgency / perusal / printing) and
  /// messenger-specific (same-day, return-copy, etc.) surcharges so the same
  /// helper works for both flows.
  int get totalSurcharges {
    return (urgencySurcharge ?? 0) +
        (perusalSurcharge ?? 0) +
        (printingSurcharge ?? 0) +
        (sameDaySurcharge ?? 0) +
        (returnCopySurcharge ?? 0) +
        (returnNonDeliverySurcharge ?? 0) +
        (localitiesSurcharge ?? 0) +
        (weightSurcharge ?? 0);
  }

  /// Subtotal before VAT (in cents).
  ///
  /// Counts the bare service, any extra-address/dropoff fees, the driver
  /// fare, and every surcharge. Should equal `totalCost - vat` when the
  /// receipt was built consistently.
  int get subtotal {
    return (serviceCost ?? 0) +
        (extraAddressCost ?? 0) +
        (driverFare ?? 0) +
        totalSurcharges;
  }
}
