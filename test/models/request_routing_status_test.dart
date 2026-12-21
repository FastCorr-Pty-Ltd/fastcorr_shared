import 'package:fastcorr_shared/models/request_routing_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RequestRoutingStatusX', () {
    test('firestoreValue matches enum name and round-trips via parse', () {
      for (final status in RequestRoutingStatus.values) {
        expect(status.firestoreValue, status.name);
        expect(RequestRoutingStatusX.parse(status.firestoreValue), status);
      }
    });

    test('parse trims whitespace and returns null for unknown/empty/null', () {
      expect(
        RequestRoutingStatusX.parse('  pendingAssignment  '),
        RequestRoutingStatus.pendingAssignment,
      );
      expect(RequestRoutingStatusX.parse(null), isNull);
      expect(RequestRoutingStatusX.parse(''), isNull);
      expect(RequestRoutingStatusX.parse('   '), isNull);
      expect(RequestRoutingStatusX.parse('invalid'), isNull);
    });
  });

  group('initialRequestRouting', () {
    test('assigns immediately when caseAssigneeId is non-empty', () {
      final result = initialRequestRouting(caseAssigneeId: '  sec-123  ');
      expect(result.assigneeId, 'sec-123');
      expect(result.routingStatus, RequestRoutingStatus.assigned);
      expect(result.routingReason, 'case_already_assigned');
      expect(result.routedAt, isNotNull);
      expect(result.routedBy, 'client');
    });

    test('stays pendingAssignment when caseAssigneeId is null or blank', () {
      for (final raw in [null, '', '   ']) {
        final result = initialRequestRouting(caseAssigneeId: raw);
        expect(result.assigneeId, isNull);
        expect(result.routingStatus, RequestRoutingStatus.pendingAssignment);
        expect(result.routingReason, 'awaiting_auto_or_manual_assignment');
        expect(result.routedAt, isNull);
        expect(result.routedBy, isNull);
      }
    });
  });
}
