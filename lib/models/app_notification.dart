import 'package:cloud_firestore/cloud_firestore.dart';

class ReportItem {
  final String id;
  final String reporterEmail;
  final String reportedEmail;
  final String category;
  final String description;
  String status;
  final DateTime createdAt;

  ReportItem({
    required this.id,
    required this.reporterEmail,
    required this.reportedEmail,
    required this.category,
    required this.description,
    this.status = 'pending',
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isStrikeGiven => status == 'strike_given';
  bool get isDismissed => status == 'dismissed';

  Map<String, dynamic> toMap() => {
        'reporterEmail': reporterEmail,
        'reportedEmail': reportedEmail,
        'category': category,
        'description': description,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory ReportItem.fromFirestore(String docId, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    return ReportItem(
      id: docId,
      reporterEmail: map['reporterEmail'] ?? '',
      reportedEmail: map['reportedEmail'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool forAdmin;
  final String? targetEmail;
  bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.forAdmin,
    this.targetEmail,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'message': message,
        'type': type,
        'forAdmin': forAdmin,
        'targetEmail': targetEmail,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory AppNotification.fromFirestore(String docId, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    return AppNotification(
      id: docId,
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? 'event_status',
      forAdmin: map['forAdmin'] ?? false,
      targetEmail: map['targetEmail'],
      isRead: map['isRead'] ?? false,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}