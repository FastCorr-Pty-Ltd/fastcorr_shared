class TransferResponse {
  final bool status;
  final String message;
  final TransferData? data;

  TransferResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory TransferResponse.fromJson(Map<String, dynamic> json) {
    return TransferResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: json['data'] != null
          ? TransferData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TransferData {
  final int integration;
  final String domain;
  final int amount;
  final String currency;
  final String source;
  final String reason;
  final String recipient;
  final String status;
  final String transferCode;
  final int id;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransferData({
    required this.integration,
    required this.domain,
    required this.amount,
    required this.currency,
    required this.source,
    required this.reason,
    required this.recipient,
    required this.status,
    required this.transferCode,
    required this.id,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransferData.fromJson(Map<String, dynamic> json) {
    return TransferData(
      integration: json['integration'] as int,
      domain: json['domain'] as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String,
      source: json['source'] as String,
      reason: json['reason'] as String,
      recipient: json['recipient'] as String,
      status: json['status'] as String,
      transferCode: json['transfer_code'] as String,
      id: json['id'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
