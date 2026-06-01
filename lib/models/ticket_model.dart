import 'package:cloud_firestore/cloud_firestore.dart';
class TicketModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String affectedDevice;
  final String status; // 'pending', 'in_progress', 'resolved'
  final String reportedByUid;
  final String reportedByName;
  final String reportedByDept;
  final DateTime reportedAt;
  final String? resolvedByUid;
  final String? resolvedByName;
  final DateTime? resolvedAt;
  final String? resolutionNotes;
  TicketModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.affectedDevice,
    required this.status,
    required this.reportedByUid,
    required this.reportedByName,
    required this.reportedByDept,
    required this.reportedAt,
    this.resolvedByUid,
    this.resolvedByName,
    this.resolvedAt,
    this.resolutionNotes,
  });
  factory TicketModel.fromMap(Map<String, dynamic> data, String documentId) {
    return TicketModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      affectedDevice: data['affectedDevice'] ?? '',
      status: data['status'] ?? 'pending',
      reportedByUid: data['reportedByUid'] ?? '',
      reportedByName: data['reportedByName'] ?? '',
      reportedByDept: data['reportedByDept'] ?? '',
      reportedAt: (data['reportedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      resolvedByUid: data['resolvedByUid'],
      resolvedByName: data['resolvedByName'],
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
      resolutionNotes: data['resolutionNotes'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'affectedDevice': affectedDevice,
      'status': status,
      'reportedByUid': reportedByUid,
      'reportedByName': reportedByName,
      'reportedByDept': reportedByDept,
      'reportedAt': Timestamp.fromDate(reportedAt),
      'resolvedByUid': resolvedByUid,
      'resolvedByName': resolvedByName,
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
      'resolutionNotes': resolutionNotes,
    };
  }
}
