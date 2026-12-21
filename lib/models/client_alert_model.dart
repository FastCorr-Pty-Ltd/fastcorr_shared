import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/utils/utils.dart';

enum ClientAlertType {
  // Litigation Request
  requestSubmitted,
  requestAccepted,
  requestArrived,
  requestPickedUp,
  requestCompleted,
  requestFailed,
  requestExpired,
  requestCanceled,
  requestRejected,

  // Delivery Order
  deliveryAccepted,
  deliveryArrivedAtPickup,
  deliveryPickedUp,
  deliveryInTransit,
  deliveryArrivedAtDestination,
  deliveryCompleted,
  deliveryFailed,
  deliveryCanceled,
  deliveryRejected,

  // Case Management
  caseCreated,
  caseUpdated,
  casePhaseChanged,
  caseDocumentUploaded,
  caseCommentAdded,

  // Trial
  trialCreated,
  trialReminder24h,
  trialReminder1h,
  trialUpdated,
  trialCancelled,

  // Chat
  chatMessage,
  chatDocumentShared,
  chatMention,

  // Payment
  paymentSuccessful,
  paymentFailed,
  paymentRefund,
  creditAdded,
  creditLow,

  // System
  accountVerification,
  inviteAccepted,
  policyUpdate,
  maintenanceScheduled,

  // Issuing workflow prompts
  issuingFollowUpDay3,
  issuingFollowUpDay7,
  issuingDocumentsReturned,
}

extension AlertTypeX on ClientAlertType {
  /// Firestore `type` value. Canonical form is snake_case.
  ///
  /// Digit suffixes stay attached when the Cloud Function already writes them
  /// that way (`trial_reminder_24h`, `issuing_follow_up_day3`).
  String get wireName {
    const overrides = <ClientAlertType, String>{
      ClientAlertType.trialReminder24h: 'trial_reminder_24h',
      ClientAlertType.trialReminder1h: 'trial_reminder_1h',
      ClientAlertType.issuingFollowUpDay3: 'issuing_follow_up_day3',
      ClientAlertType.issuingFollowUpDay7: 'issuing_follow_up_day7',
    };
    return overrides[this] ?? _camelToSnake(name);
  }

  /// Accepts snake_case and legacy camelCase enum names. Unknown values are
  /// skipped so one bad document cannot blank the inbox.
  static ClientAlertType? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return _byWire[raw] ?? _byWire[_camelToSnake(raw)];
  }

  static final Map<String, ClientAlertType> _byWire = {
    for (final type in ClientAlertType.values) ...{
      type.wireName: type,
      type.name: type,
    },
  };

  static String _camelToSnake(String raw) {
    final out = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final char = raw[i];
      final isUpper = char.toUpperCase() == char && char.toLowerCase() != char;
      final prev = i > 0 ? raw[i - 1] : '';
      final prevIsLower =
          prev.isNotEmpty && prev.toLowerCase() == prev && prev.toUpperCase() != prev;
      if (isUpper && i > 0 && prevIsLower) out.write('_');
      out.write(char.toLowerCase());
    }
    return out.toString();
  }

  /// Categorizes as 'Litigation' if the enum starts with 'request'
  bool get isLitigation => name.startsWith('request');

  /// Categorizes as 'Delivery' if the enum starts with 'delivery'
  bool get isDelivery => name.startsWith('delivery');

  /// Categorizes as 'Trial' if the enum starts with 'trial'
  bool get isTrial => name.startsWith('trial');

  /// Categorizes as 'Payment' if the enum starts with 'payment' or 'credit'
  bool get isPayment => name.startsWith('payment') || name.startsWith('credit');

  /// Email is reserved for outcomes the lawyer should see even if the app is closed.
  bool get shouldSendEmail {
    switch (this) {
      case ClientAlertType.requestCompleted:
      case ClientAlertType.requestFailed:
      case ClientAlertType.requestExpired:
      case ClientAlertType.requestCanceled:
      case ClientAlertType.requestRejected:
      case ClientAlertType.deliveryCompleted:
      case ClientAlertType.deliveryFailed:
      case ClientAlertType.deliveryCanceled:
      case ClientAlertType.deliveryRejected:
      case ClientAlertType.paymentSuccessful:
      case ClientAlertType.paymentFailed:
      case ClientAlertType.paymentRefund:
      case ClientAlertType.creditLow:
      case ClientAlertType.trialReminder24h:
      case ClientAlertType.trialReminder1h:
      case ClientAlertType.issuingFollowUpDay3:
      case ClientAlertType.issuingFollowUpDay7:
      case ClientAlertType.issuingDocumentsReturned:
        return true;
      default:
        return false;
    }
  }

  bool get isCritical =>
      this == ClientAlertType.requestExpired ||
      this == ClientAlertType.requestFailed ||
      this == ClientAlertType.requestCanceled ||
      this == ClientAlertType.requestRejected ||
      this == ClientAlertType.deliveryFailed ||
      this == ClientAlertType.deliveryCanceled ||
      this == ClientAlertType.deliveryRejected ||
      this == ClientAlertType.paymentFailed ||
      this == ClientAlertType.trialReminder1h ||
      this == ClientAlertType.creditLow;
}

class ClientAlertModel {
  final String id;
  final String taskId;
  final String userId;
  final ClientAlertType type;
  final String title;
  final String body;
  final String officeId;
  final Timestamp sentAt;
  final bool acknowledged;
  final bool read;
  final String? recipientEmail;
  final bool sendEmail;
  final Map<String, dynamic>? data;

  ClientAlertModel({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.officeId,
    required this.sentAt,
    this.acknowledged = false,
    this.read = false,
    this.recipientEmail,
    this.sendEmail = false,
    this.data,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'taskId': taskId,
    'userId': userId,
    'type': type.wireName,
    'title': title,
    'body': body,
    'officeId': officeId,
    'sentAt': sentAt,
    'acknowledged': acknowledged,
    'read': read,
    'recipientEmail': recipientEmail,
    'sendEmail': sendEmail,
    'data': data,
  };

  static ClientAlertModel fromJson(Map<String, Object?> json) {
    final type = AlertTypeX.tryParse(json['type'] as String?);
    if (type == null) {
      throw FormatException(
        'Unknown client alert type: ${json['type']}',
      );
    }
    return ClientAlertModel(
      id: json['id'] as String,
      taskId: json['taskId'] as String? ?? '',
      userId: json['userId'] as String,
      type: type,
      title: json['title'] as String,
      body: json['body'] as String,
      officeId: json['officeId'] as String? ?? '',
      sentAt: processedTimestamp(json['sentAt'])!,
      acknowledged: json['acknowledged'] as bool? ?? false,
      read: json['read'] as bool? ?? false,
      recipientEmail: json['recipientEmail'] as String? ?? '',
      sendEmail: json['sendEmail'] as bool? ?? false,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  /// Returns null when [type] is missing or not a known alert. Callers that
  /// read a list should skip nulls.
  static ClientAlertModel? tryFromSnapshot(DocumentSnapshot snap) {
    try {
      final raw = snap.data();
      if (raw is! Map<String, dynamic>) return null;
      final type = AlertTypeX.tryParse(raw['type'] as String?);
      if (type == null) return null;
      return ClientAlertModel(
        id: snap.id,
        taskId: raw['taskId'] as String? ?? '',
        userId: raw['userId'] as String,
        type: type,
        title: raw['title'] as String? ?? '',
        body: raw['body'] as String? ?? '',
        officeId: raw['officeId'] as String? ?? '',
        sentAt:
            processedTimestamp(raw['sentAt']) ??
            Timestamp.fromDate(DateTime.now()),
        acknowledged: raw['acknowledged'] as bool? ?? false,
        read: raw['read'] as bool? ?? false,
        recipientEmail: raw['recipientEmail'] as String? ?? '',
        sendEmail: raw['sendEmail'] as bool? ?? false,
        data: raw['data'] is Map<String, dynamic>
            ? raw['data'] as Map<String, dynamic>
            : null,
      );
    } catch (e, stackTrace) {
      log(
        'ClientAlertModel: skipped ${snap.id}: $e',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  factory ClientAlertModel.fromSnapshot(DocumentSnapshot snap) {
    final parsed = tryFromSnapshot(snap);
    if (parsed == null) {
      throw FormatException('Unreadable notification ${snap.id}');
    }
    return parsed;
  }

  ClientAlertModel copyWith({
    String? id,
    String? taskId,
    String? userId,
    ClientAlertType? type,
    String? title,
    String? body,
    String? officeId,
    Timestamp? sentAt,
    bool? acknowledged,
    bool? read,
    String? recipientEmail,
    bool? sendEmail,
    Map<String, dynamic>? data,
  }) {
    return ClientAlertModel(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      officeId: officeId ?? this.officeId,
      sentAt: sentAt ?? this.sentAt,
      acknowledged: acknowledged ?? this.acknowledged,
      read: read ?? this.read,
      recipientEmail: recipientEmail ?? this.recipientEmail,
      sendEmail: sendEmail ?? this.sendEmail,
      data: data ?? this.data,
    );
  }

  // =============================================================================
  // NOTIFICATION PRESENTATION HELPERS
  // =============================================================================

  /// Get formatted time since sent
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(sentAt.toDate());

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  /// Get notification icon based on type
  String get icon {
    switch (type) {
      case ClientAlertType.requestSubmitted:
        return '📝';
      case ClientAlertType.requestAccepted:
      case ClientAlertType.deliveryAccepted:
        return '✅';
      case ClientAlertType.requestArrived:
      case ClientAlertType.deliveryArrivedAtPickup:
      case ClientAlertType.deliveryArrivedAtDestination:
        return '📍';
      case ClientAlertType.requestPickedUp:
      case ClientAlertType.deliveryPickedUp:
        return '📦';
      case ClientAlertType.requestCompleted:
      case ClientAlertType.deliveryCompleted:
        return '🎉';
      case ClientAlertType.requestFailed:
      case ClientAlertType.requestCanceled:
      case ClientAlertType.requestRejected:
      case ClientAlertType.deliveryFailed:
      case ClientAlertType.deliveryCanceled:
      case ClientAlertType.deliveryRejected:
      case ClientAlertType.paymentFailed:
        return '❌';
      case ClientAlertType.requestExpired:
      case ClientAlertType.trialReminder24h:
      case ClientAlertType.trialReminder1h:
        return '⏰';
      case ClientAlertType.deliveryInTransit:
        return '🚗';
      case ClientAlertType.caseCreated:
        return '📁';
      case ClientAlertType.caseUpdated:
      case ClientAlertType.trialUpdated:
        return '🔄';
      case ClientAlertType.casePhaseChanged:
        return '⚖️';
      case ClientAlertType.caseDocumentUploaded:
        return '📄';
      case ClientAlertType.caseCommentAdded:
      case ClientAlertType.chatMessage:
        return '💬';
      case ClientAlertType.trialCreated:
        return '📅';
      case ClientAlertType.trialCancelled:
        return '🚫';
      case ClientAlertType.chatDocumentShared:
        return '📎';
      case ClientAlertType.chatMention:
        return '👤';
      case ClientAlertType.paymentSuccessful:
        return '💳';
      case ClientAlertType.paymentRefund:
      case ClientAlertType.creditAdded:
        return '💰';
      case ClientAlertType.creditLow:
        return '⚠️';
      case ClientAlertType.accountVerification:
        return '✔️';
      case ClientAlertType.inviteAccepted:
        return '👥';
      case ClientAlertType.policyUpdate:
        return '📋';
      case ClientAlertType.maintenanceScheduled:
        return '🔧';
      case ClientAlertType.issuingFollowUpDay3:
      case ClientAlertType.issuingFollowUpDay7:
        return '🏛️';
      case ClientAlertType.issuingDocumentsReturned:
        return '📄';
    }
  }

  /// Get notification color based on type
  String get color {
    switch (type) {
      // Green
      case ClientAlertType.requestSubmitted:
      case ClientAlertType.requestAccepted:
      case ClientAlertType.deliveryAccepted:
      case ClientAlertType.caseCreated:
      case ClientAlertType.trialCreated:
      case ClientAlertType.paymentSuccessful:
      case ClientAlertType.creditAdded:
        return '#2ED573';

      // Orange
      case ClientAlertType.requestArrived:
      case ClientAlertType.requestPickedUp:
      case ClientAlertType.deliveryArrivedAtPickup:
      case ClientAlertType.deliveryPickedUp:
      case ClientAlertType.deliveryInTransit:
      case ClientAlertType.deliveryArrivedAtDestination:
      case ClientAlertType.casePhaseChanged:
      case ClientAlertType.trialReminder24h:
      case ClientAlertType.creditLow:
        return '#FFA502';

      // Blue
      case ClientAlertType.requestCompleted:
      case ClientAlertType.deliveryCompleted:
      case ClientAlertType.caseUpdated:
      case ClientAlertType.caseDocumentUploaded:
      case ClientAlertType.trialUpdated:
      case ClientAlertType.paymentRefund:
        return '#3742FA';

      // Red
      case ClientAlertType.requestFailed:
      case ClientAlertType.requestExpired:
      case ClientAlertType.requestCanceled:
      case ClientAlertType.requestRejected:
      case ClientAlertType.deliveryFailed:
      case ClientAlertType.deliveryCanceled:
      case ClientAlertType.deliveryRejected:
      case ClientAlertType.trialReminder1h:
      case ClientAlertType.trialCancelled:
      case ClientAlertType.paymentFailed:
        return '#FF6B6B';

      // Purple
      case ClientAlertType.caseCommentAdded:
      case ClientAlertType.chatMessage:
      case ClientAlertType.chatDocumentShared:
      case ClientAlertType.chatMention:
        return '#9C88FF';

      // System
      case ClientAlertType.accountVerification:
      case ClientAlertType.inviteAccepted:
      case ClientAlertType.policyUpdate:
      case ClientAlertType.maintenanceScheduled:
        return '#3742FA';
      case ClientAlertType.issuingFollowUpDay3:
      case ClientAlertType.issuingFollowUpDay7:
        return '#FFA502';
      case ClientAlertType.issuingDocumentsReturned:
        return '#2ED573';
    }
  }
}
