import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/client_alert_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stores alert types as snake_case', () {
    final alert = ClientAlertModel(
      id: 'a',
      taskId: 'order-1',
      userId: 'lawyer-1',
      type: ClientAlertType.requestAccepted,
      title: 'Accepted',
      body: 'A driver accepted the request.',
      officeId: 'office-1',
      sentAt: Timestamp.fromDate(DateTime.utc(2026, 10, 12)),
    );

    expect(alert.toJson()['type'], 'request_accepted');
    expect(ClientAlertType.trialReminder24h.wireName, 'trial_reminder_24h');
    expect(ClientAlertType.issuingFollowUpDay3.wireName, 'issuing_follow_up_day3');
    expect(ClientAlertType.requestCanceled.wireName, 'request_canceled');
  });

  test('parses snake_case, legacy camelCase, and skips unknown types', () {
    final parsed = [
      'payment_successful',
      'requestAccepted',
      'not_a_real_alert',
      'request_canceled',
    ].map(AlertTypeX.tryParse).whereType<ClientAlertType>().toList();

    expect(parsed, [
      ClientAlertType.paymentSuccessful,
      ClientAlertType.requestAccepted,
      ClientAlertType.requestCanceled,
    ]);
    expect(AlertTypeX.tryParse(null), isNull);
  });

  test('fromJson reads a snake_case document', () {
    final alert = ClientAlertModel.fromJson({
      'id': 'n1',
      'taskId': 'order-1',
      'userId': 'lawyer-1',
      'type': 'delivery_picked_up',
      'title': 'Picked up',
      'body': 'Documents are on the way.',
      'officeId': 'office-1',
      'sentAt': Timestamp.fromDate(DateTime.utc(2026, 10, 12)),
      'read': false,
    });

    expect(alert.type, ClientAlertType.deliveryPickedUp);
  });

  test('emails only the important outcomes', () {
    const emailed = [
      ClientAlertType.requestCompleted,
      ClientAlertType.requestCanceled,
      ClientAlertType.requestRejected,
      ClientAlertType.deliveryCompleted,
      ClientAlertType.deliveryFailed,
      ClientAlertType.paymentSuccessful,
      ClientAlertType.paymentFailed,
      ClientAlertType.creditLow,
      ClientAlertType.trialReminder24h,
      ClientAlertType.issuingFollowUpDay3,
    ];
    final inApp = [
      ClientAlertType.requestAccepted,
      ClientAlertType.requestPickedUp,
      ClientAlertType.deliveryArrivedAtPickup,
      ClientAlertType.chatMessage,
      ClientAlertType.trialCreated,
    ];

    for (final type in emailed) {
      expect(type.shouldSendEmail, isTrue, reason: type.wireName);
    }
    for (final type in inApp) {
      expect(type.shouldSendEmail, isFalse, reason: type.wireName);
    }
  });
}
