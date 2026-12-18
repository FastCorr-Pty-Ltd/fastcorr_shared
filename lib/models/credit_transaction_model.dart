import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';

enum TransactionType { topup, deduction, unknown }

class CreditTransactionModel {
  final String orgId;
  final int amount; // Stored as cents/minor value
  final TransactionType type;
  final String? jobId;
  final String? serviceDetails;
  final String? paymentReference;
  final Timestamp date;
  final String processedBy;
  final String? invoiceUrl;

  CreditTransactionModel({
    required this.orgId,
    required this.amount,
    required this.type,
    this.jobId,
    this.serviceDetails,
    this.paymentReference,
    this.invoiceUrl,
    required this.date,
    required this.processedBy,
  });

  factory CreditTransactionModel.fromJson(Map<String, dynamic> json) {
    final typeString = (json['type'] as String?) ?? 'unknown';
    final proccesedDate = processedTimestamp(json['date']) ??
        processedTimestamp(json['createdAt']) ??
        Timestamp.now();
    TransactionType tyype;
    switch (typeString) {
      case 'topup':
        tyype = TransactionType.topup;
        break;
      case 'deduction':
        tyype = TransactionType.deduction;
        break;
      default:
        tyype = TransactionType.unknown;
    }

    final amount = (json['amount'] as num?)?.toInt() ??
        (json['amountMinor'] as num?)?.toInt() ??
        0;

    if (tyype == TransactionType.topup) {
      return CreditTransactionModel(
        orgId: json['orgId'],
        amount: amount,
        type: tyype,
        paymentReference: json['paymentReference'],
        processedBy: json['processedBy'] ?? 'system',
        date: proccesedDate,
        invoiceUrl: json['invoiceUrl'],
      );
    } else if (tyype == TransactionType.deduction) {
      return CreditTransactionModel(
        orgId: json['orgId'],
        amount: amount,
        type: tyype,
        jobId: json['jobId'],
        serviceDetails: json['serviceDetails'],
        processedBy: json['processedBy'] ?? 'system',
        date: proccesedDate,
        invoiceUrl: json['invoiceUrl'],
      );
    } else {
      return CreditTransactionModel(
        orgId: json['orgId'],
        amount: amount,
        type: TransactionType.unknown,
        processedBy: 'N/A',
        date: proccesedDate,
        invoiceUrl: json['invoiceUrl'],
      );
    }
  }

  factory CreditTransactionModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data();
    if (data is Map<String, dynamic>) {
      return CreditTransactionModel.fromJson(data);
    }
    return CreditTransactionModel.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orgId': orgId,
      'amount': amount,
      'type': type.name,
      'jobId': jobId ?? 'N/A',
      'serviceDetails': serviceDetails ?? 'N/A',
      'paymentReference': paymentReference ?? 'N/A',
      'date': date.toDate().toIso8601String(),
      'processedBy': processedBy,
      'invoiceUrl': invoiceUrl ?? 'N/A',
    };
  }

  CreditTransactionModel copyWith({
    String? orgId,
    int? amount,
    TransactionType? type,
    String? jobId,
    String? serviceDetails,
    String? paymentReference,
    Timestamp? date,
    String? processedBy,
    String? invoiceUrl,
  }) {
    return CreditTransactionModel(
      orgId: orgId ?? this.orgId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      jobId: jobId ?? this.jobId,
      serviceDetails: serviceDetails ?? this.serviceDetails,
      paymentReference: paymentReference ?? this.paymentReference,
      date: date ?? this.date,
      processedBy: processedBy ?? this.processedBy,
      invoiceUrl: invoiceUrl ?? this.invoiceUrl,
    );
  }
}
