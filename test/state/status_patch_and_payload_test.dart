import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/order_model.dart';
import 'package:fastcorr_shared/models/request_model.dart';
import 'package:fastcorr_shared/state/state.dart';
import 'package:flutter_test/flutter_test.dart';

RequestModel _sampleRequest({
  Status? status = Status.assigned,
  OrderType? orderType = OrderType.litigation,
  String caseFileId = 'case-1',
  String? assigneeId = 'sec-1',
  String? driverId,
  String? statusBeforeCancelPending,
  ActionType actionType = ActionType.serveAndFile,
  bool issuingWorkflow = false,
}) {
  return RequestModel(
    orderId: 'req-1',
    title: 'Serve & File Summons',
    lawyerId: 'law-1',
    createdAt: DateTime.utc(2026, 1, 1),
    dueDate: DateTime.utc(2026, 1, 5),
    priority: Priority.standard,
    caseFileId: caseFileId,
    courtId: 'court-1',
    officeId: 'office-1',
    orgId: 'org-1',
    serviceId: 'srv-1',
    actionType: actionType,
    phase: 1,
    status: status,
    orderType: orderType,
    assigneeId: assigneeId,
    driverId: driverId,
    statusBeforeCancelPending: statusBeforeCancelPending,
    issuingWorkflow: issuingWorkflow,
  );
}

OrderModel _sampleOrder({
  Status status = Status.accepted,
  String? driverId = 'drv-1',
  String? caseFileId = 'case-9',
}) {
  return OrderModel(
    orderId: 'ord-1',
    serviceTitle: 'Deliver Documents',
    orgId: 'org-1',
    lawyerId: 'law-1',
    pickupAddress: '123 Main St',
    senderName: 'Jane',
    senderPhone: '0123456789',
    senderEmail: 'jane@firm.co.za',
    status: status,
    dropoffList: const [],
    cost: 15000,
    driverFare: 8000,
    selfService: false,
    driverId: driverId,
    caseFileId: caseFileId,
  );
}

void main() {
  group('orderStatusFromTaskStatus', () {
    test('maps Status.assigned to OrderStatus.accepted and leaves others unchanged', () {
      expect(orderStatusFromTaskStatus(Status.assigned), OrderStatus.accepted);
      for (final status in Status.values) {
        if (status == Status.assigned) continue;
        expect(orderStatusFromTaskStatus(status), status);
      }
    });
  });

  group('buildRequestStatusPatch & buildDeliveryOrderStatusPatch', () {
    test('stamps status, updatedAt, timestampField, reasonField, and canceledBy', () {
      final transition = Transition(
        from: Status.assigned,
        to: Status.canceled,
        flows: const {RequestFlow.litigation},
        actors: const {ActorRole.officeAdmin},
        timestampField: 'canceledAt',
        requiresReason: true,
        reasonField: 'cancelReason',
      );

      final patch = buildRequestStatusPatch(
        transition: transition,
        to: Status.canceled,
        actor: ActorRole.officeAdmin,
        reason: 'Client withdrew instruction',
      );

      expect(patch['status'], 'canceled');
      expect(patch['updatedAt'], isA<Timestamp>());
      expect(patch['canceledAt'], patch['updatedAt']);
      expect(patch['cancelReason'], 'Client withdrew instruction');
      expect(patch['canceledBy'], ActorRole.officeAdmin.name);
      expect(patch.containsKey('lastUpdated'), isFalse);
    });

    test('records statusBeforeCancelPending when entering cancelPending', () {
      final transition = Transition(
        from: Status.inProgress,
        to: Status.cancelPending,
        flows: const {RequestFlow.litigation},
        actors: const {ActorRole.lawyer},
        timestampField: 'cancelPendingAt',
      );

      final patch = buildRequestStatusPatch(
        transition: transition,
        to: Status.cancelPending,
        actor: ActorRole.lawyer,
      );

      expect(patch['status'], 'cancelPending');
      expect(patch['statusBeforeCancelPending'], 'inProgress');
      expect(patch['cancelPendingAt'], patch['updatedAt']);
    });

    test('clears cancelPending fields when leaving cancelPending', () {
      final transition = Transition(
        from: Status.cancelPending,
        to: Status.inProgress,
        flows: const {RequestFlow.litigation},
        actors: const {ActorRole.officeAdmin},
      );

      final patch = buildRequestStatusPatch(
        transition: transition,
        to: Status.inProgress,
        actor: ActorRole.officeAdmin,
      );

      expect(patch['statusBeforeCancelPending'], isA<FieldValue>());
      expect(patch['cancelPendingAt'], isA<FieldValue>());
    });

    test('buildDeliveryOrderStatusPatch mirrors updatedAt into lastUpdated', () {
      final transition = Transition(
        from: Status.pending,
        to: Status.accepted,
        flows: const {RequestFlow.messenger},
        actors: const {ActorRole.driver},
        timestampField: 'acceptedAt',
      );

      final patch = buildDeliveryOrderStatusPatch(
        transition: transition,
        to: Status.accepted,
        actor: ActorRole.driver,
        actorUserId: 'driver_uid_1',
      );

      expect(patch['status'], 'accepted');
      expect(patch['acceptedAt'], patch['updatedAt']);
      expect(patch['lastUpdated'], patch['updatedAt']);
      expect(patch['updatedBy'], 'driver_uid_1');
    });

    test('stamps updatedBy only when actorUserId is non-empty', () {
      final transition = Transition(
        from: Status.pending,
        to: Status.assigned,
        flows: const {RequestFlow.litigation},
        actors: const {ActorRole.officeAdmin},
      );

      final withActor = buildRequestStatusPatch(
        transition: transition,
        to: Status.assigned,
        actor: ActorRole.officeAdmin,
        actorUserId: 'staff_1',
      );
      final withoutActor = buildRequestStatusPatch(
        transition: transition,
        to: Status.assigned,
        actor: ActorRole.officeAdmin,
      );

      expect(withActor['updatedBy'], 'staff_1');
      expect(withoutActor.containsKey('updatedBy'), isFalse);
    });
  });

  group('pending cancellation payloads', () {
    test('buildLitigationPendingCancellationPayload normalizes empty caseFileId to null', () {
      final req = _sampleRequest(caseFileId: '   ');
      final payload = buildLitigationPendingCancellationPayload(
        request: req,
        previousStatus: 'assigned',
        requestCostCents: 25000,
        cancelReason: 'Duplicate order',
        lawyerEmail: 'law@firm.co.za',
        lawyerPhone: '0820000000',
        lawyerName: 'Adv. Smith',
      );

      expect(payload['requestId'], 'req-1');
      expect(payload['lawyerId'], 'law-1');
      expect(payload['officeId'], 'office-1');
      expect(payload['orderType'], 'litigation');
      expect(payload['previousStatus'], 'assigned');
      expect(payload['requestCost'], 25000);
      expect(payload['caseFileId'], isNull);
      expect(payload['cancelReason'], 'Duplicate order');
      expect(payload['rollbackStatus'], 'pending');
      expect(payload['canceledAt'], isA<Timestamp>());

      final snap = payload['snapshot'] as Map<String, dynamic>;
      expect(snap['orderId'], 'req-1');
      expect(snap['caseFileId'], isNull);
      expect(snap['assigneeId'], 'sec-1');
    });

    test('buildMessengerPendingCancellationPayload stamps messenger orderType and defaults', () {
      final order = _sampleOrder();
      final payload = buildMessengerPendingCancellationPayload(
        order: order,
        officeId: 'office-7',
        previousStatus: 'accepted',
        requestCostCents: 15000,
      );

      expect(payload['requestId'], 'ord-1');
      expect(payload['officeId'], 'office-7');
      expect(payload['orderType'], 'messenger');
      expect(payload['caseFileId'], 'case-9');
      expect(payload['lawyerEmail'], '');
      expect(payload['cancelReason'], '');
      expect(payload['rollbackStatus'], 'pending');

      final snap = payload['snapshot'] as Map<String, dynamic>;
      expect(snap['title'], 'Deliver Documents');
      expect(snap['driverId'], 'drv-1');
      expect(snap['orderType'], 'messenger');
    });
  });

  group('RequestModelState adapter', () {
    test('defaults null status to pending and null orderType to litigation', () {
      final state = RequestModelState(
        _sampleRequest(status: null, orderType: null, issuingWorkflow: true),
      );
      expect(state.currentStatus, Status.pending);
      expect(state.flow, RequestFlow.litigation);
      expect(state.subjectId, 'req-1');
      expect(state.issuingWorkflow, isTrue);
    });

    test('respects messenger orderType when present on RequestModel', () {
      final state = RequestModelState(
        _sampleRequest(
          status: Status.accepted,
          orderType: OrderType.messenger,
          driverId: 'drv-5',
        ),
      );
      expect(state.currentStatus, Status.accepted);
      expect(state.flow, RequestFlow.messenger);
      expect(state.driverId, 'drv-5');
    });
  });
}
