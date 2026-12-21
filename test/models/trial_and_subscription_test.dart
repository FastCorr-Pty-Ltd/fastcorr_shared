import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/subscription_status.dart';
import 'package:fastcorr_shared/models/trial_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionStatus', () {
    test('isPremium is true only for active, trial, and gracePeriod', () {
      expect(SubscriptionStatus.active.isPremium, isTrue);
      expect(SubscriptionStatus.trial.isPremium, isTrue);
      expect(SubscriptionStatus.gracePeriod.isPremium, isTrue);

      expect(SubscriptionStatus.none.isPremium, isFalse);
      expect(SubscriptionStatus.expired.isPremium, isFalse);
      expect(SubscriptionStatus.cancelled.isPremium, isFalse);
    });

    test('isActive is true only for active and trial', () {
      expect(SubscriptionStatus.active.isActive, isTrue);
      expect(SubscriptionStatus.trial.isActive, isTrue);

      expect(SubscriptionStatus.gracePeriod.isActive, isFalse);
      expect(SubscriptionStatus.none.isActive, isFalse);
      expect(SubscriptionStatus.expired.isActive, isFalse);
      expect(SubscriptionStatus.cancelled.isActive, isFalse);
    });

    test('displayName returns non-empty human-readable labels for all statuses', () {
      expect(SubscriptionStatus.none.displayName, 'No Subscription');
      expect(SubscriptionStatus.trial.displayName, 'Trial');
      expect(SubscriptionStatus.active.displayName, 'Active');
      expect(SubscriptionStatus.expired.displayName, 'Expired');
      expect(SubscriptionStatus.gracePeriod.displayName, 'Grace Period');
      expect(SubscriptionStatus.cancelled.displayName, 'Cancelled');
    });
  });

  group('TrialModel', () {
    test('round-trips via fromJson and toJson with full fields', () {
      final trialDate = Timestamp.fromDate(DateTime.utc(2026, 8, 20, 9, 0));
      final updatedAt = Timestamp.fromDate(DateTime.utc(2026, 8, 1, 14, 0));

      final model = TrialModel.fromJson({
        'trialId': 'trial-1',
        'litNumber': 'LIT-2026-001',
        'courtId': 'court-jhb',
        'courtName': 'Johannesburg High Court',
        'officeId': 'office-1',
        'managerId': 'mgr-1',
        'managerName': 'Manager One',
        'orgId': 'org-1',
        'assigneeId': 'sec-1',
        'correspondentId': 'corr-1',
        'correspondentName': 'Corr Firm',
        'lawyerId': 'law-1',
        'status': 'pendingConfirmation',
        'trialDate': trialDate,
        'trialOutcome': 'Adjourned',
        'capitalAmount': 500000,
        'opposingAttorney': 'Opp Law',
        'opposingAttorneyId': 'opp-1',
        'scale': 'A',
        'type': 'preTrial',
        'updatedAt': updatedAt,
      });

      expect(model.trialId, 'trial-1');
      expect(model.status, TrialStatus.pendingConfirmation);
      expect(model.type, TrialType.preTrial);
      expect(model.capitalAmount, 500000);
      expect(model.trialDate, trialDate);
      expect(model.updatedAt, updatedAt);

      final json = model.toJson();
      expect(json['status'], 'pendingConfirmation');
      expect(json['type'], 'preTrial');
      expect(json['updatedAt'], updatedAt);
    });

    test('normalizes status/type casing, separators, and numeric coercion', () {
      final model = TrialModel.fromJson({
        'status': 'resolved_by_client',
        'type': 'pre-trial',
        'capitalAmount': '125000',
        'trialDate': {'_seconds': 1780000000, '_nanoseconds': 0},
        'counselBriefs': ['not-a-map', {'bad': 'entry'}],
      });

      expect(model.trialId, 'unknown');
      expect(model.status, TrialStatus.resolvedByClient);
      expect(model.type, TrialType.preTrial);
      expect(model.capitalAmount, 125000);
      expect(model.trialDate, Timestamp(1780000000, 0));
    });

    test('falls back safely when optional/invalid values are passed', () {
      final model = TrialModel.fromJson({
        'status': 'does_not_exist',
        'type': 'unknown_type',
        'capitalAmount': 123.7,
        'trialDate': 'invalid-date',
      });

      expect(model.status, TrialStatus.pending);
      expect(model.type, TrialType.trial);
      expect(model.capitalAmount, 124);
      expect(model.trialDate, isA<Timestamp>());
    });

    test('copyWith overrides specified fields and preserves others', () {
      final original = TrialModel.fromJson({
        'trialId': 't-1',
        'litNumber': 'LIT-1',
        'status': 'pending',
        'type': 'trial',
        'capitalAmount': 1000,
      });

      final updated = original.copyWith(
        status: TrialStatus.settled,
        trialOutcome: 'Settled out of court',
        capitalAmount: 2000,
      );

      expect(updated.trialId, 't-1');
      expect(updated.litNumber, 'LIT-1');
      expect(updated.status, TrialStatus.settled);
      expect(updated.trialOutcome, 'Settled out of court');
      expect(updated.capitalAmount, 2000);
    });
  });
}
