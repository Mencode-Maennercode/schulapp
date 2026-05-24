import 'package:cloud_firestore/cloud_firestore.dart';

class PointTransaction {
  final String id;
  final String teacherId;
  final String teacherName;
  final String classId;
  final String className;
  final String actionId;
  final String actionLabel;
  final int points;
  final DateTime timestamp;
  final String? comment;

  PointTransaction({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.classId,
    required this.className,
    required this.actionId,
    required this.actionLabel,
    required this.points,
    required this.timestamp,
    this.comment,
  });

  bool get isPositive => points > 0;
  bool get isNegative => points < 0;
  bool get hasComment => comment != null && comment!.isNotEmpty;

  factory PointTransaction.fromMap(Map<String, dynamic> map, String id) {
    return PointTransaction(
      id: id,
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      classId: map['classId'] ?? '',
      className: map['className'] ?? '',
      actionId: map['actionId'] ?? '',
      actionLabel: map['actionLabel'] ?? '',
      points: map['points'] ?? 0,
      timestamp: map['timestamp'] is Timestamp 
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      comment: map['comment'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'teacherId': teacherId,
      'teacherName': teacherName,
      'classId': classId,
      'className': className,
      'actionId': actionId,
      'actionLabel': actionLabel,
      'points': points,
      'timestamp': timestamp.millisecondsSinceEpoch,
      if (comment != null && comment!.isNotEmpty) 'comment': comment,
    };
  }
}
