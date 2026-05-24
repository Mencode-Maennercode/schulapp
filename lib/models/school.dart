import 'package:cloud_firestore/cloud_firestore.dart';

class School {
  final String id;
  final String name;
  final String address;
  final String postalCode;
  final String city;
  final String federalState;
  final String schoolForm;
  final String? logoUrl;
  final DateTime createdAt;
  final bool allowCustomPoints;
  final bool analyticsEnabled;
  final bool analyticsFeatureUnlocked;
  final String leaderboardAccessMode;
  final Map<String, dynamic>? leaderboardCredentials;

  School({
    required this.id,
    required this.name,
    required this.address,
    this.postalCode = '',
    this.city = '',
    required this.federalState,
    required this.schoolForm,
    this.logoUrl,
    required this.createdAt,
    this.allowCustomPoints = true,
    this.analyticsEnabled = false,
    this.analyticsFeatureUnlocked = false,
    this.leaderboardAccessMode = 'public',
    this.leaderboardCredentials,
  });

  factory School.fromMap(Map<String, dynamic> map, String id) {
    return School(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      postalCode: map['postalCode'] ?? '',
      city: map['city'] ?? '',
      federalState: map['federalState'] ?? '',
      schoolForm: map['schoolForm'] ?? 'sonstige',
      logoUrl: map['logoUrl'],
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      allowCustomPoints: map['allowCustomPoints'] ?? true,
      analyticsEnabled: map['analyticsEnabled'] ?? false,
      analyticsFeatureUnlocked: map['analyticsFeatureUnlocked'] ?? false,
      leaderboardAccessMode: map['leaderboardAccessMode'] ?? 'public',
      leaderboardCredentials: map['leaderboardCredentials'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'postalCode': postalCode,
      'city': city,
      'federalState': federalState,
      'schoolForm': schoolForm,
      'logoUrl': logoUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'allowCustomPoints': allowCustomPoints,
      'analyticsEnabled': analyticsEnabled,
      'analyticsFeatureUnlocked': analyticsFeatureUnlocked,
      'leaderboardAccessMode': leaderboardAccessMode,
      'leaderboardCredentials': leaderboardCredentials,
    };
  }

  School copyWith({
    String? id,
    String? name,
    String? address,
    String? postalCode,
    String? city,
    String? federalState,
    String? schoolForm,
    String? logoUrl,
    DateTime? createdAt,
    bool? allowCustomPoints,
    bool? analyticsEnabled,
    bool? analyticsFeatureUnlocked,
    String? leaderboardAccessMode,
    Map<String, dynamic>? leaderboardCredentials,
  }) {
    return School(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      federalState: federalState ?? this.federalState,
      schoolForm: schoolForm ?? this.schoolForm,
      logoUrl: logoUrl ?? this.logoUrl,
      createdAt: createdAt ?? this.createdAt,
      allowCustomPoints: allowCustomPoints ?? this.allowCustomPoints,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      analyticsFeatureUnlocked: analyticsFeatureUnlocked ?? this.analyticsFeatureUnlocked,
      leaderboardAccessMode: leaderboardAccessMode ?? this.leaderboardAccessMode,
      leaderboardCredentials: leaderboardCredentials ?? this.leaderboardCredentials,
    );
  }
}
