import 'package:cloud_firestore/cloud_firestore.dart';

class Teacher {
  final String id;
  final String name;
  final String email;
  final bool isAdmin;
  final List<String> assignedClassIds;
  final DateTime createdAt;
  final bool hasRegistered;
  final DateTime? lastLoginAt;

  Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.isAdmin,
    required this.assignedClassIds,
    required this.createdAt,
    this.hasRegistered = false,
    this.lastLoginAt,
  });

  factory Teacher.fromMap(Map<String, dynamic> map, String id) {
    return Teacher(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      assignedClassIds: List<String>.from(map['assignedClassIds'] ?? []),
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      hasRegistered: map['hasRegistered'] ?? false,
      lastLoginAt: map['lastLoginAt'] != null
          ? map['lastLoginAt'] is Timestamp
              ? (map['lastLoginAt'] as Timestamp).toDate()
              : DateTime.fromMillisecondsSinceEpoch(map['lastLoginAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'isAdmin': isAdmin,
      'assignedClassIds': assignedClassIds,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'hasRegistered': hasRegistered,
      'lastLoginAt': lastLoginAt?.millisecondsSinceEpoch,
    };
  }

  Teacher copyWith({
    String? id,
    String? name,
    String? email,
    bool? isAdmin,
    List<String>? assignedClassIds,
    DateTime? createdAt,
    bool? hasRegistered,
    DateTime? lastLoginAt,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      isAdmin: isAdmin ?? this.isAdmin,
      assignedClassIds: assignedClassIds ?? this.assignedClassIds,
      createdAt: createdAt ?? this.createdAt,
      hasRegistered: hasRegistered ?? this.hasRegistered,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
