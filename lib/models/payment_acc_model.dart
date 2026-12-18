import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';

class PaymentAccModel {
  final String? accountNumber, bankCode, bankName;
  final String? paystackRecCode;

  PaymentAccModel({
    this.accountNumber,
    this.bankCode,
    this.bankName,
    this.paystackRecCode,
  });

  factory PaymentAccModel.fromJson(Map<String, dynamic> json) {
    return PaymentAccModel(
      accountNumber: json['accountNumber'],
      bankCode: json['bankCode'],
      bankName: json['bankName'],
      paystackRecCode: json['paystackRecCode'],
    );
  }

  factory PaymentAccModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return PaymentAccModel(
      accountNumber: data['accountNumber'],
      bankCode: data['bankCode'],
      bankName: data['bankName'],
      paystackRecCode: data['paystackRecCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountNumber': accountNumber,
      'bankCode': bankCode,
      'bankName': bankName,
      'paystackRecCode': paystackRecCode,
    };
  }
}

class TransactionModel {
  final String? transferCode;
  final String recipientCode;
  final int amount;
  final String reason;
  final String status;
  final Timestamp createdAt;

  TransactionModel({
    required this.transferCode,
    required this.recipientCode,
    required this.amount,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      transferCode: json['transfer_code'] ?? json['transferCode'],
      recipientCode: json['recipientCode'] ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      reason: json['reason'] ?? '',
      status: json['status'] ?? '',
      createdAt: processedTimestamp(json['createdAt']) ?? Timestamp.now(),
    );
  }

  factory TransactionModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return TransactionModel(
      transferCode: data['transferCode'] ?? data['transfer_code'],
      recipientCode: data['recipientCode'] ?? '',
      amount: (data['amount'] as num?)?.toInt() ?? 0,
      reason: data['reason'] ?? '',
      status: data['status'] ?? '',
      createdAt: processedTimestamp(data['createdAt']) ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transferCode': transferCode,
      'recipientCode': recipientCode,
      'amount': amount,
      'reason': reason,
      'status': status,
      'createdAt': createdAt.toDate().toIso8601String(),
    };
  }
}

/// Alias used by the driver app (which also has its own [TransactionModel]).
typedef TxModel = TransactionModel;
