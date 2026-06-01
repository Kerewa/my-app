import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String itemName;
  final int quantity;
  final String? ticketId; // linked ticket if any
  final String status; // 'ordered', 'delivered'
  final String orderedByUid;
  final String orderedByName;
  final DateTime orderedAt;
  final DateTime? deliveredAt;
  final String? deliveryNotes;
  OrderModel({
    required this.id,
    required this.itemName,
    required this.quantity,
    this.ticketId,
    required this.status,
    required this.orderedByUid,
    required this.orderedByName,
    required this.orderedAt,
    this.deliveredAt,
    this.deliveryNotes,
  });
  factory OrderModel.fromMap(Map<String, dynamic> data, String documentId) {
    return OrderModel(
      id: documentId,
      itemName: data['itemName'] ?? '',
      quantity: data['quantity'] ?? 1,
      ticketId: data['ticketId'],
      status: data['status'] ?? 'ordered',
      orderedByUid: data['orderedByUid'] ?? '',
      orderedByName: data['orderedByName'] ?? '',
      orderedAt: (data['orderedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deliveredAt: (data['deliveredAt'] as Timestamp?)?.toDate(),
      deliveryNotes: data['deliveryNotes'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'itemName': itemName,
      'quantity': quantity,
      'ticketId': ticketId,
      'status': status,
      'orderedByUid': orderedByUid,
      'orderedByName': orderedByName,
      'orderedAt': Timestamp.fromDate(orderedAt),
      'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
      'deliveryNotes': deliveryNotes,
    };
  }
}
