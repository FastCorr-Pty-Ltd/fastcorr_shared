import 'package:fastcorr_shared/models/issuing_workflow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('matchIssuingService', () {
    test('matches sheriff-required issuing services case-insensitively', () {
      const sheriffServices = [
        'Issue Deliver to Sheriff & Return My Copy',
        '  issue at court, serve & return my copy  ',
        'ISSUE AT COURT, SERVE, FILE & RETURN MY COPY',
        'Issue, Set Down, Serve & Return My Copy',
        'Issue Summons',
        'Issue an Application',
      ];

      for (final name in sheriffServices) {
        final match = matchIssuingService(name);
        expect(match.isIssuing, isTrue, reason: name);
        expect(match.requiresSheriff, isTrue, reason: name);
      }
    });

    test('matches issuing-only services without sheriff requirement', () {
      const issuingOnlyServices = [
        'Issue at Court & Upload Digital Copy',
        'Issue, Set Down & Return My Copy',
        'Upliftt Court Order & Issue Writ',
      ];

      for (final name in issuingOnlyServices) {
        final match = matchIssuingService(name);
        expect(match.isIssuing, isTrue, reason: name);
        expect(match.requiresSheriff, isFalse, reason: name);
      }
    });

    test('returns non-issuing for null, empty, or unrelated services', () {
      for (final name in [null, '', '   ', 'Serve & File', 'Court Appearance']) {
        final match = matchIssuingService(name);
        expect(match.isIssuing, isFalse, reason: '$name');
        expect(match.requiresSheriff, isFalse, reason: '$name');
      }
    });
  });

  group('parseIssuingStage', () {
    test('parses enum instance and valid string names', () {
      expect(parseIssuingStage(IssuingStage.sheriffServe), IssuingStage.sheriffServe);
      for (final stage in IssuingStage.values) {
        expect(parseIssuingStage(stage.name), stage);
      }
    });

    test('returns null for invalid, empty, or non-string values', () {
      expect(parseIssuingStage(null), isNull);
      expect(parseIssuingStage(''), isNull);
      expect(parseIssuingStage('unknown_stage'), isNull);
      expect(parseIssuingStage(123), isNull);
    });
  });

  group('parseIssuingTripKind', () {
    test('parses enum instance and valid string names', () {
      expect(parseIssuingTripKind(IssuingTripKind.followUp), IssuingTripKind.followUp);
      for (final kind in IssuingTripKind.values) {
        expect(parseIssuingTripKind(kind.name), kind);
      }
    });

    test('returns null for invalid, empty, or non-string values', () {
      expect(parseIssuingTripKind(null), isNull);
      expect(parseIssuingTripKind(''), isNull);
      expect(parseIssuingTripKind('bogus'), isNull);
      expect(parseIssuingTripKind(false), isNull);
    });
  });

  test('handling fee constants are R50.00 (5000 cents)', () {
    expect(kIssuingFollowUpFeeCents, 5000);
    expect(kIssuingSheriffHandlingFeeCents, 5000);
  });
}
