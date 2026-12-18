import 'package:cloud_firestore/cloud_firestore.dart';

enum QuantumLevel { low, medium, high }

enum CorrespondentRole { correspondent, senior_correspondent, supervisor }

class CorrespondentModel {
  final String? correspondentId;
  final String name;
  final String email;
  final String phone;
  final String officeId;
  final CorrespondentRole role;
  final String? jurisdiction;
  final String? court;
  final DateTime createdAt;
  final DateTime? lastActive;
  final bool isActive;
  final List<String> assignedJurisdictions;
  final List<String> assignedTrials;
  final List<String> assignedCourts;
  final Map<String, dynamic>? performanceMetrics;
  final String? profileImageUrl;
  final String? notes;
  final String? address;
  final String? emergencyContact;
  final QuantumLevel? quantumLevel;
  final List<DateTime>? availability;

  CorrespondentModel({
    this.correspondentId,
    required this.name,
    required this.email,
    required this.phone,
    this.officeId = '',
    this.role = CorrespondentRole.correspondent,
    this.jurisdiction,
    this.court,
    required this.createdAt,
    this.lastActive,
    this.isActive = true,
    this.assignedJurisdictions = const [],
    this.assignedTrials = const [],
    this.assignedCourts = const [],
    this.performanceMetrics,
    this.profileImageUrl,
    this.notes,
    this.address,
    this.emergencyContact,
    this.quantumLevel,
    this.availability,
  });

  static DateTime _parseDateTime(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }

  static DateTime? _parseNullableDateTime(dynamic raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  static CorrespondentRole _parseRole(dynamic raw) {
    if (raw is String) {
      for (final r in CorrespondentRole.values) {
        if (r.name == raw) return r;
      }
    }
    return CorrespondentRole.correspondent;
  }

  static QuantumLevel? _parseQuantum(dynamic raw) {
    if (raw is String) {
      for (final q in QuantumLevel.values) {
        if (q.name == raw) return q;
      }
    }
    return null;
  }

  factory CorrespondentModel.fromJson(Map<String, dynamic> json) {
    return CorrespondentModel(
      correspondentId: json['correspondentId'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      officeId: json['officeId'] ?? '',
      role: _parseRole(json['role']),
      jurisdiction: json['jurisdiction'],
      court: json['court'],
      createdAt: _parseDateTime(json['createdAt']),
      lastActive: _parseNullableDateTime(json['lastActive']),
      isActive: json['isActive'] ?? true,
      assignedJurisdictions:
          (json['assignedJurisdictions'] as List?)?.cast<String>() ?? [],
      assignedTrials: (json['assignedTrials'] as List?)?.cast<String>() ?? [],
      assignedCourts: (json['assignedCourts'] as List?)?.cast<String>() ?? [],
      performanceMetrics: json['performanceMetrics'] != null
          ? Map<String, dynamic>.from(json['performanceMetrics'])
          : null,
      profileImageUrl: json['profileImageUrl'],
      notes: json['notes'],
      address: json['address'],
      emergencyContact: json['emergencyContact'],
      quantumLevel: _parseQuantum(json['quantumLevel']),
      availability: _parseAvailabilityDates(json['availability']),
    );
  }

  factory CorrespondentModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return CorrespondentModel(
      correspondentId: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      officeId: data['officeId'] ?? '',
      role: _parseRole(data['role']),
      jurisdiction: data['jurisdiction'],
      court: data['court'],
      createdAt: _parseDateTime(data['createdAt']),
      lastActive: _parseNullableDateTime(data['lastActive']),
      isActive: data['isActive'] ?? true,
      assignedJurisdictions:
          (data['assignedJurisdictions'] as List?)?.cast<String>() ?? [],
      assignedTrials: (data['assignedTrials'] as List?)?.cast<String>() ?? [],
      assignedCourts: (data['assignedCourts'] as List?)?.cast<String>() ?? [],
      performanceMetrics: data['performanceMetrics'] != null
          ? Map<String, dynamic>.from(data['performanceMetrics'])
          : null,
      profileImageUrl: data['profileImageUrl'],
      notes: data['notes'],
      address: data['address'],
      emergencyContact: data['emergencyContact'],
      quantumLevel: _parseQuantum(data['quantumLevel']),
      availability: _parseAvailabilityDates(data['availability']),
    );
  }

  /// Calendar slots live under `availability/{slotId}`. This parent-doc list
  /// is display-only and may be stored as timestamps or epoch millis.
  static List<DateTime> _parseAvailabilityDates(dynamic raw) {
    if (raw is! List) return [];
    final dates = <DateTime>[];
    for (final item in raw) {
      if (item is DateTime) {
        dates.add(item);
      } else if (item is Timestamp) {
        dates.add(item.toDate());
      } else if (item is int) {
        dates.add(DateTime.fromMillisecondsSinceEpoch(item));
      }
    }
    return dates;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'officeId': officeId,
      'role': role.name,
      'jurisdiction': jurisdiction,
      'court': court,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastActive': lastActive?.millisecondsSinceEpoch,
      'isActive': isActive,
      'assignedJurisdictions': assignedJurisdictions,
      'assignedTrials': assignedTrials,
      if (assignedCourts.isNotEmpty) 'assignedCourts': assignedCourts,
      'performanceMetrics': performanceMetrics,
      'profileImageUrl': profileImageUrl,
      'notes': notes,
      'address': address,
      'emergencyContact': emergencyContact,
      'quantumLevel': quantumLevel?.name,
      'availability': availability,
    };
  }

  static CorrespondentModel empty = CorrespondentModel(
    name: '',
    email: '',
    phone: '',
    officeId: '',
    createdAt: DateTime.now(),
  );

  CorrespondentModel copyWith({
    String? correspondentId,
    String? name,
    String? email,
    String? phone,
    String? officeId,
    CorrespondentRole? role,
    String? jurisdiction,
    String? court,
    DateTime? createdAt,
    DateTime? lastActive,
    bool? isActive,
    List<String>? assignedJurisdictions,
    List<String>? assignedTrials,
    List<String>? assignedCourts,
    Map<String, dynamic>? performanceMetrics,
    String? profileImageUrl,
    String? notes,
    String? address,
    String? emergencyContact,
    QuantumLevel? quantumLevel,
    List<DateTime>? availability,
  }) {
    return CorrespondentModel(
      correspondentId: correspondentId ?? this.correspondentId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      officeId: officeId ?? this.officeId,
      role: role ?? this.role,
      jurisdiction: jurisdiction ?? this.jurisdiction,
      court: court ?? this.court,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      isActive: isActive ?? this.isActive,
      assignedJurisdictions:
          assignedJurisdictions ?? this.assignedJurisdictions,
      assignedTrials: assignedTrials ?? this.assignedTrials,
      assignedCourts: assignedCourts ?? this.assignedCourts,
      performanceMetrics: performanceMetrics ?? this.performanceMetrics,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      notes: notes ?? this.notes,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      quantumLevel: quantumLevel ?? this.quantumLevel,
      availability: availability ?? this.availability,
    );
  }

  /// Get performance metrics
  Map<String, dynamic> get metrics {
    return performanceMetrics ??
        {
          'totalTasks': 0,
          'completedTasks': 0,
          'overdueTasks': 0,
          'averageCompletionTime': 0.0,
          'successRate': 0.0,
          'tasksByJurisdiction': {},
          'tasksByTrial': {},
          'tasksByCourt': {},
        };
  }

  /// Get completion rate
  double get completionRate {
    final total = metrics['totalTasks'] ?? 0;
    final completed = metrics['completedTasks'] ?? 0;
    return total > 0 ? (completed / total) * 100 : 0.0;
  }

  /// Get overdue rate
  double get overdueRate {
    final total = metrics['totalTasks'] ?? 0;
    final overdue = metrics['overdueTasks'] ?? 0;
    return total > 0 ? (overdue / total) * 100 : 0.0;
  }

  /// Get average completion time
  double get averageCompletionTime {
    return metrics['averageCompletionTime'] ?? 0.0;
  }

  /// Get success rate
  double get successRate {
    return metrics['successRate'] ?? 0.0;
  }

  /// Get tasks by jurisdiction
  Map<String, int> get tasksByJurisdiction {
    return Map<String, int>.from(metrics['tasksByJurisdiction'] ?? {});
  }

  /// Get tasks by court
  Map<String, int> get tasksByCourt {
    return Map<String, int>.from(
      metrics['tasksByTrial'] ?? metrics['tasksByCourt'] ?? {},
    );
  }

  /// Check if correspondent is available for a specific jurisdiction
  bool isAvailableForJurisdiction(String jurisdiction) {
    return assignedJurisdictions.contains(jurisdiction) && isActive;
  }

  /// Check if correspondent is available for a specific court
  bool isAvailableForCourt(String court) {
    return (assignedTrials.contains(court) || assignedCourts.contains(court)) &&
        isActive;
  }
}
