import 'package:cloud_firestore/cloud_firestore.dart';

class PolicyModel {
  final String id;
  final String title;
  final String policy;
  final Timestamp lastUpdated;
  final String? category; // 'client' or 'company' for filtering

  PolicyModel({
    required this.id,
    required this.title,
    required this.policy,
    required this.lastUpdated,
    this.category,
  });

  factory PolicyModel.fromJson(Map<String, dynamic> json) {
    return PolicyModel(
      id: json['id'],
      title: json['title'],
      policy: json['policy'],
      lastUpdated: json['lastUpdated'],
      category: json['category'],
    );
  }

  factory PolicyModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return PolicyModel(
      id: snap.id,
      title: data['title'] ?? '',
      policy: data['policy'] ?? '',
      lastUpdated: data['lastUpdated'] ?? Timestamp.now(),
      category: data['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'policy': policy,
      'lastUpdated': lastUpdated,
      if (category != null) 'category': category,
    };
  }

  copyWith({
    String? id,
    String? title,
    String? policy,
    Timestamp? lastUpdated,
    String? category,
  }) {
    return PolicyModel(
      id: id ?? this.id,
      title: title ?? this.title,
      policy: policy ?? this.policy,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      category: category ?? this.category,
    );
  }
}
