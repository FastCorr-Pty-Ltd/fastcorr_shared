import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/case_message_metadata.dart';
import 'package:fastcorr_shared/models/unified_case_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UnifiedCaseMessage & DocumentAttachment', () {
    final fixedTime = DateTime.utc(2026, 4, 10, 12, 0, 0);

    DocumentAttachment makeAttachment(String id, int size) => DocumentAttachment(
          id: id,
          fileName: '$id.pdf',
          fileUrl: 'https://example.com/$id.pdf',
          fileType: 'application/pdf',
          fileSize: size,
          uploadedAt: fixedTime,
          uploadedBy: 'user-1',
        );

    test('round-trips toJson and fromJson including attachments and metadata', () {
      final att = makeAttachment('att-1', 2048);
      final msg = UnifiedCaseMessage(
        id: 'msg-1',
        caseId: 'case-1',
        orgId: 'org-1',
        type: UnifiedMessageType.document,
        senderId: 'sec-1',
        senderName: 'Sarah',
        senderRole: UnifiedParticipantRole.secretary,
        content: 'Uploaded stamped summons',
        attachments: [att],
        timestamp: fixedTime,
        status: MessageStatus.delivered,
        readBy: const ['sec-1'],
        replyToMessageId: 'msg-0',
        metadata: const {'orderId': 'ord-9'},
      );

      final json = msg.toJson();
      expect(json['timestamp'], isA<Timestamp>());

      final decoded = UnifiedCaseMessage.fromJson(json);
      expect(decoded.id, 'msg-1');
      expect(decoded.type, UnifiedMessageType.document);
      expect(decoded.senderRole, UnifiedParticipantRole.secretary);
      expect(decoded.status, MessageStatus.delivered);
      expect(decoded.attachments, hasLength(1));
      expect(decoded.attachments.first.fileName, 'att-1.pdf');
      expect(decoded.attachments.first.fileSize, 2048);
      expect(decoded.readBy, ['sec-1']);
      expect(decoded.replyToMessageId, 'msg-0');
      expect(decoded.metadata['orderId'], 'ord-9');
    });

    test('fromJson falls back to defaults for unknown enum values', () {
      final decoded = UnifiedCaseMessage.fromJson({
        'id': 'msg-2',
        'caseId': 'case-1',
        'orgId': 'org-1',
        'type': 'unknown_type',
        'senderId': 'u-1',
        'senderName': 'User',
        'senderRole': 'unknown_role',
        'content': 'Hello',
        'timestamp': Timestamp.fromDate(fixedTime),
        'status': 'unknown_status',
      });

      expect(decoded.type, UnifiedMessageType.chatMessage);
      expect(decoded.senderRole, UnifiedParticipantRole.observer);
      expect(decoded.status, MessageStatus.sent);
      expect(decoded.attachments, isEmpty);
      expect(decoded.readBy, isEmpty);
    });

    test('markAsReadBy is idempotent and updates status to read', () {
      final msg = UnifiedCaseMessage.chat(
        id: 'msg-3',
        caseId: 'case-1',
        orgId: 'org-1',
        senderId: 'law-1',
        senderName: 'Adv. Lee',
        senderRole: UnifiedParticipantRole.lawyer,
        content: 'Please confirm filing',
      );

      expect(msg.isReadBy('sec-1'), isFalse);

      final once = msg.markAsReadBy('sec-1');
      expect(once.isReadBy('sec-1'), isTrue);
      expect(once.status, MessageStatus.read);
      expect(once.readBy, ['sec-1']);

      final twice = once.markAsReadBy('sec-1');
      expect(identical(twice, once), isTrue);
    });

    test('attachment helpers and display names return expected values', () {
      final msg = UnifiedCaseMessage.document(
        id: 'msg-4',
        caseId: 'case-1',
        orgId: 'org-1',
        senderId: 'law-1',
        senderName: 'Adv. Lee',
        senderRole: UnifiedParticipantRole.lawyer,
        content: 'Two docs',
        attachments: [makeAttachment('a', 1000), makeAttachment('b', 2500)],
      );

      expect(msg.hasAttachments, isTrue);
      expect(msg.attachmentCount, 2);
      expect(msg.totalAttachmentSize, 3500);
      expect(msg.typeDisplayName, 'Document');
      expect(msg.senderRoleDisplayName, 'Attorney');
    });

    test('equality and hashCode depend solely on id', () {
      final a = UnifiedCaseMessage.systemLog(
        id: 'same-id',
        caseId: 'c1',
        orgId: 'o1',
        content: 'First',
      );
      final b = UnifiedCaseMessage.systemNotification(
        id: 'same-id',
        caseId: 'c2',
        orgId: 'o2',
        content: 'Second',
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });
  });

  group('case_message_metadata helpers', () {
    test('buildFilingReturnTaskCompletedMetadata includes only non-empty optionals', () {
      final minimal = buildFilingReturnTaskCompletedMetadata(
        returnedTaskId: 'rt-1',
        orderId: '',
        filingReturnType: null,
        idempotencyKey: '',
      );
      expect(minimal, {
        kCaseMessageMetaEventType: caseEventFilingReturnCompleted,
        kCaseMessageMetaReturnedTaskId: 'rt-1',
      });

      final full = buildFilingReturnTaskCompletedMetadata(
        returnedTaskId: 'rt-2',
        orderId: 'ord-5',
        filingReturnType: 'stamped_summons',
        idempotencyKey: 'idem-99',
      );
      expect(full[kCaseMessageMetaOrderId], 'ord-5');
      expect(full[kCaseMessageMetaFilingReturn], {'type': 'stamped_summons'});
      expect(full[kCaseMessageMetaIdempotencyKey], 'idem-99');
    });

    test('caseMessageDocumentId is deterministic and unique per (caseId, idempotencyKey)', () {
      final id1 = caseMessageDocumentId(caseId: 'case-1', idempotencyKey: 'key-1');
      final id2 = caseMessageDocumentId(caseId: 'case-1', idempotencyKey: 'key-1');
      final idDifferentKey = caseMessageDocumentId(caseId: 'case-1', idempotencyKey: 'key-2');
      final idDifferentCase = caseMessageDocumentId(caseId: 'case-2', idempotencyKey: 'key-1');

      expect(id1, id2);
      expect(id1, isNot(idDifferentKey));
      expect(id1, isNot(idDifferentCase));
      expect(id1.length, 36); // standard UUID v5 string
    });

    test('CaseCommsSendException formats stage, cause, and cleanedUp list', () {
      final ex = CaseCommsSendException(
        CaseCommsSendStage.messageWrite,
        'permission-denied',
        attachmentIdsCleanedUp: const ['att-1'],
      );
      expect(ex.toString(), contains('messageWrite'));
      expect(ex.toString(), contains('permission-denied'));
      expect(ex.toString(), contains('att-1'));
    });
  });
}
