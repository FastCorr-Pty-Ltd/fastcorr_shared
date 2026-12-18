import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String id;
  final String orderId;
  final List<String> participants;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastMessageSender;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;
  final List<Map<String, dynamic>>? typingUsers;

  /// Legacy alias retained for admin callers that referred to [orderId] as [caseFileId].
  String get caseFileId => orderId;

  ChatRoomModel({
    required this.id,
    String? orderId,
    String? caseFileId,
    required this.participants,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageSender,
    this.status = 'active',
    required this.createdAt,
    DateTime? updatedAt,
    this.archivedAt,
    this.typingUsers,
  })  : orderId = orderId ?? caseFileId ?? '',
        updatedAt = updatedAt ?? createdAt;

  factory ChatRoomModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return ChatRoomModel(
      id: (data['id'] as String?)?.isNotEmpty == true ? data['id'] : doc.id,
      orderId: data['orderId'] ?? '',
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'],
      lastMessageAt: _parseNullableDateTime(data['lastMessageAt']),
      lastMessageSender: data['lastMessageSender'],
      status: data['status'] ?? 'active',
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseNullableDateTime(data['updatedAt']) ??
          _parseDateTime(data['createdAt']),
      archivedAt: _parseNullableDateTime(data['archivedAt']),
      typingUsers: data['typingUsers'] != null
          ? List<Map<String, dynamic>>.from(
              (data['typingUsers'] as List).map(
                (e) => Map<String, dynamic>.from(e as Map),
              ),
            )
          : null,
    );
  }

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    final created = _parseDateTime(json['createdAt']);
    return ChatRoomModel(
      id: json['id'] ?? '',
      orderId: json['orderId'] ?? '',
      participants: List<String>.from(json['participants'] ?? []),
      lastMessage: json['lastMessage'],
      lastMessageAt: _parseNullableDateTime(json['lastMessageAt']),
      lastMessageSender: json['lastMessageSender'],
      status: json['status'] ?? 'active',
      createdAt: created,
      updatedAt: _parseNullableDateTime(json['updatedAt']) ?? created,
      archivedAt: _parseNullableDateTime(json['archivedAt']),
      typingUsers: json['typingUsers'] != null
          ? List<Map<String, dynamic>>.from(
              (json['typingUsers'] as List).map(
                (e) => Map<String, dynamic>.from(e as Map),
              ),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt?.toIso8601String(),
      'lastMessageSender': lastMessageSender,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'archivedAt': archivedAt?.toIso8601String(),
      'typingUsers': typingUsers,
    };
  }

  static DateTime _parseDateTime(dynamic value) {
    return _parseNullableDateTime(value) ?? DateTime.now();
  }

  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  ChatRoomModel copyWith({
    String? id,
    String? orderId,
    String? caseFileId,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageAt,
    String? lastMessageSender,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? archivedAt,
    List<Map<String, dynamic>>? typingUsers,
  }) {
    return ChatRoomModel(
      id: id ?? this.id,
      orderId: orderId ?? caseFileId ?? this.orderId,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessageSender: lastMessageSender ?? this.lastMessageSender,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      typingUsers: typingUsers ?? this.typingUsers,
    );
  }
}
