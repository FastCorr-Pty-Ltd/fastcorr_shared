import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fastcorr_shared/models/models.dart';

/// A shared service for retrieving and managing read/delete state on user
/// notifications. Notification creation is handled exclusively by Cloud
/// Functions (Single Source of Truth); Firestore rules deny client creates.
class SharedClientAlertService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Newest alerts for the inbox. Older rows stay in Firestore until cleared.
  static const int userNotificationListLimit = 100;
  static const int _batchChunkSize = 500;

  CollectionReference get _notificationsRef =>
      _firestore.collection('notifications');

  /// No-op retained only for source compatibility.
  ///
  /// Cross-user notifications are created exclusively by Cloud Functions on
  /// domain writes (`fastcorr_backend`), and `firestore.rules` enforces
  /// `allow create: if false;` on `notifications/{notificationId}`.
  @Deprecated(
    'Notifications are created exclusively by Cloud Functions on domain writes.',
  )
  Future<void> sendNotification({
    required String userId,
    required ClientAlertType type,
    required String title,
    required String body,
    String? taskId,
    String? officeId,
    String? recipientEmail,
    Map<String, dynamic>? extraData,
  }) async {
    log(
      'SharedClientAlertService: ignored deprecated client sendNotification '
      '(type=${type.wireName}, userId=$userId); backend triggers own creation.',
    );
  }

  /// Get a stream of notifications for a specific user, ordered by most recent first
  Stream<List<ClientAlertModel>> getUserNotificationsStream(String userId) {
    return _notificationsRef
        .where('userId', isEqualTo: userId)
        .orderBy('sentAt', descending: true)
        .limit(userNotificationListLimit)
        .snapshots()
        .map((snapshot) {
          final alerts = <ClientAlertModel>[];
          for (final doc in snapshot.docs) {
            final alert = ClientAlertModel.tryFromSnapshot(doc);
            if (alert != null) alerts.add(alert);
          }
          return alerts;
        });
  }

  /// Get a stream of unread notifications for a specific user
  Stream<int> getUnreadCountStream(String userId) {
    return _notificationsRef
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Mark a specific notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationsRef.doc(notificationId).update({'read': true});
    } catch (e) {
      log('SharedClientAlertService: ❌ Failed to mark as read: $e');
    }
  }

  /// Mark all notifications as read for a specific user
  Future<void> markAllAsRead(String userId) async {
    try {
      final querySnapshot = await _notificationsRef
          .where('userId', isEqualTo: userId)
          .where('read', isEqualTo: false)
          .get();

      if (querySnapshot.docs.isEmpty) return;

      final refs = querySnapshot.docs.map((doc) => doc.reference).toList();
      await _commitInChunks(refs, (batch, ref) {
        batch.update(ref, {'read': true});
      });
      log(
        'SharedClientAlertService: ✅ Marked ${querySnapshot.docs.length} notifications as read',
      );
    } catch (e) {
      log('SharedClientAlertService: ❌ Failed to mark all as read: $e');
    }
  }

  /// Delete a specific notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationsRef.doc(notificationId).delete();
    } catch (e) {
      log('SharedClientAlertService: ❌ Failed to delete notification: $e');
    }
  }

  /// Delete all notifications for a specific user
  Future<void> clearAllNotifications(String userId) async {
    try {
      final querySnapshot = await _notificationsRef
          .where('userId', isEqualTo: userId)
          .get();

      if (querySnapshot.docs.isEmpty) return;

      final refs = querySnapshot.docs.map((doc) => doc.reference).toList();
      await _commitInChunks(refs, (batch, ref) {
        batch.delete(ref);
      });
      log(
        'SharedClientAlertService: ✅ Cleared ${querySnapshot.docs.length} notifications',
      );
    } catch (e) {
      log('SharedClientAlertService: ❌ Failed to clear notifications: $e');
    }
  }

  Future<void> _commitInChunks(
    List<DocumentReference> refs,
    void Function(WriteBatch batch, DocumentReference ref) write,
  ) async {
    for (var i = 0; i < refs.length; i += _batchChunkSize) {
      final end = i + _batchChunkSize > refs.length
          ? refs.length
          : i + _batchChunkSize;
      final batch = _firestore.batch();
      for (final ref in refs.sublist(i, end)) {
        write(batch, ref);
      }
      await batch.commit();
    }
  }
}
