import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Represents the successful verification data from the Paystack API.
@immutable
class PaystackTransactionModel {
  final String status;
  final String reference;
  final int amountInCents;
  final String currency;
  final String channel;
  final String gatewayResponse;
  final Timestamp? paidAt;
  final PaystackCustomer? customer;
  final PaystackAuthorization? authorization;
  final String? invoiceUrl;

  const PaystackTransactionModel({
    required this.status,
    required this.reference,
    required this.amountInCents,
    required this.currency,
    required this.channel,
    required this.gatewayResponse,
    required this.paidAt,
    this.customer,
    this.authorization,
    this.invoiceUrl,
  });

  /// A convenience getter to check if the transaction was successful.
  bool get isSuccess => status == 'success';

  /// A convenience getter to get the amount in the main currency unit (e.g., Rands).
  double get amountInZAR => amountInCents / 100.0;

  factory PaystackTransactionModel.fromJson(Map<String, dynamic> json) {
    // The main transaction data is nested inside the 'data' key
    final data = json['data'] as Map<String, dynamic>;

    return PaystackTransactionModel(
      status: data['status'] as String? ?? 'unknown',
      reference: data['reference'] as String? ?? 'no_reference',
      amountInCents: data['amount'] as int? ?? 0,
      currency: data['currency'] as String? ?? 'ZAR',
      channel: data['channel'] as String? ?? 'unknown',
      gatewayResponse: data['gateway_response'] as String? ?? 'No response',

      paidAt: data['paid_at'] != null
          ? Timestamp.fromDate(DateTime.parse(data['paid_at'] as String))
          : null,

      customer: data['customer'] != null
          ? PaystackCustomer.fromJson(data['customer'] as Map<String, dynamic>)
          : null,

      authorization: data['authorization'] != null
          ? PaystackAuthorization.fromJson(
              data['authorization'] as Map<String, dynamic>)
          : null,

      // The invoiceUrl is not part of the Paystack response, so we handle it separately.
      invoiceUrl: data['invoiceUrl'] as String?,
    );
  }

  factory PaystackTransactionModel.fromSnapshot(DocumentSnapshot snapshot) {
    return PaystackTransactionModel.fromJson(
        snapshot.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'reference': reference,
      'amountInCents': amountInCents,
      'currency': currency,
      'channel': channel,
      'gatewayResponse': gatewayResponse,
      'paidAt': paidAt?.toDate().toIso8601String(),
      'customer': customer?.toJson(),
      'authorization': authorization?.toJson(),
      'invoiceUrl': invoiceUrl,
    };
  }

  PaystackTransactionModel copyWith({
    String? status,
    String? reference,
    int? amountInCents,
    String? currency,
    String? channel,
    String? gatewayResponse,
    Timestamp? paidAt,
    PaystackCustomer? customer,
    PaystackAuthorization? authorization,
    String? invoiceUrl,
  }) {
    return PaystackTransactionModel(
      status: status ?? this.status,
      reference: reference ?? this.reference,
      amountInCents: amountInCents ?? this.amountInCents,
      currency: currency ?? this.currency,
      channel: channel ?? this.channel,
      gatewayResponse: gatewayResponse ?? this.gatewayResponse,
      paidAt: paidAt ?? this.paidAt,
      customer: customer ?? this.customer,
      authorization: authorization ?? this.authorization,
      invoiceUrl: invoiceUrl ?? this.invoiceUrl,
    );
  }
}

/// Represents the customer information within a Paystack transaction.
@immutable
class PaystackCustomer {
  final String email;
  final String customerCode;

  const PaystackCustomer({required this.email, required this.customerCode});

  factory PaystackCustomer.fromJson(Map<String, dynamic> json) {
    return PaystackCustomer(
      email: json['email'] as String,
      customerCode: json['customer_code'] as String,
    );
  }

  factory PaystackCustomer.fromSnapshot(DocumentSnapshot snapshot) {
    return PaystackCustomer.fromJson(snapshot.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'customerCode': customerCode,
    };
  }
}

/// Represents the payment authorization details.
@immutable
class PaystackAuthorization {
  final String authorizationCode;
  final String cardType;
  final String last4;
  final String bank;
  final bool reusable;

  const PaystackAuthorization({
    required this.authorizationCode,
    required this.cardType,
    required this.last4,
    required this.bank,
    required this.reusable,
  });

  factory PaystackAuthorization.fromJson(Map<String, dynamic> json) {
    return PaystackAuthorization(
      authorizationCode: json['authorization_code'] as String,
      cardType: json['card_type'] as String,
      last4: json['last4'] as String,
      bank: json['bank'] as String,
      reusable: json['reusable'] as bool,
    );
  }

  factory PaystackAuthorization.fromSnapshot(DocumentSnapshot snapshot) {
    return PaystackAuthorization.fromJson(
        snapshot.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toJson() {
    return {
      'authorizationCode': authorizationCode,
      'cardType': cardType,
      'last4': last4,
      'bank': bank,
      'reusable': reusable
    };
  }
}
