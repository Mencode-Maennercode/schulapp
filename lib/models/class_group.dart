import 'package:cloud_firestore/cloud_firestore.dart';

class ClassGroup {
  final String id;
  final String name;
  final int grade;
  final String suffix;
  final bool active;
  final DateTime createdAt;

  ClassGroup({
    required this.id,
    required this.name,
    required this.grade,
    required this.suffix,
    required this.active,
    required this.createdAt,
  });

  String get displayName => '$grade$suffix';

  factory ClassGroup.fromMap(Map<String, dynamic> map, String id) {
    return ClassGroup(
      id: id,
      name: map['name'] ?? '',
      grade: map['grade'] ?? 0,
      suffix: map['suffix'] ?? '',
      active: map['active'] ?? true,
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'grade': grade,
      'suffix': suffix,
      'active': active,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  ClassGroup copyWith({
    String? id,
    String? name,
    int? grade,
    String? suffix,
    bool? active,
    DateTime? createdAt,
  }) {
    return ClassGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      suffix: suffix ?? this.suffix,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
