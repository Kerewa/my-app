import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
class StoreProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  bool _useMockMode = true;
  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  // Mock list of store orders
  final List<OrderModel> _mockOrders = [
    OrderModel(
      id: 'order_1',
      itemName: 'HP LaserJet 400 Printer',
      quantity: 1,
      ticketId: 'ticket_1',
      status: 'ordered',
      orderedByUid: 'ict_staff_1',
      orderedByName: 'John Smith',
      orderedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    OrderModel(
      id: 'order_2',
      itemName: 'RJ45 Connectors Cat6 (Box of 100)',
      quantity: 2,
      status: 'delivered',
      orderedByUid: 'ict_staff_1',
      orderedByName: 'John Smith',
      orderedAt: DateTime.now().subtract(const Duration(days: 3)),
      deliveredAt: DateTime.now().subtract(const Duration(days: 1)),
      deliveryNotes: 'Delivered by Office Depot. Stored in ICT room cabinet B.',
    ),
  ];
  void setMockMode(bool enabled) {
    _useMockMode = enabled;
    if (_useMockMode && _orders.isEmpty) {
      _orders = List.from(_mockOrders);
    }
    notifyListeners();
  }
  // Stream orders
  Stream<List<OrderModel>> getOrdersStream() {
    if (_useMockMode) {
      return Stream.value(_orders);
    } else {
      return _firestore
          .collection('store_orders')
          .orderBy('orderedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return OrderModel.fromMap(doc.data(), doc.id);
        }).toList();
      });
    }
  }
  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (_useMockMode) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_orders.isEmpty) {
          _orders = List.from(_mockOrders);
        }
      } else {
        QuerySnapshot snapshot = await _firestore
            .collection('store_orders')
            .orderBy('orderedAt', descending: true)
            .get();
        _orders = snapshot.docs.map((doc) {
          return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();
      }
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> createOrder({
    required String itemName,
    required int quantity,
    String? ticketId,
    required String orderedByUid,
    required String orderedByName,
  }) async {
    final orderMap = {
      'itemName': itemName,
      'quantity': quantity,
      'ticketId': ticketId,
      'status': 'ordered',
      'orderedByUid': orderedByUid,
      'orderedByName': orderedByName,
      'orderedAt': Timestamp.now(),
      'deliveredAt': null,
      'deliveryNotes': null,
    };
    if (_useMockMode) {
      final newOrder = OrderModel(
        id: 'mock_order_${DateTime.now().millisecondsSinceEpoch}',
        itemName: itemName,
        quantity: quantity,
        ticketId: ticketId,
        status: 'ordered',
        orderedByUid: orderedByUid,
        orderedByName: orderedByName,
        orderedAt: DateTime.now(),
      );
      _orders.insert(0, newOrder);
      notifyListeners();
    } else {
      await _firestore.collection('store_orders').add(orderMap);
      await fetchOrders();
    }
  }
  Future<void> deliverOrder({
    required String orderId,
    required String notes,
  }) async {
    if (_useMockMode) {
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        final order = _orders[index];
        _orders[index] = OrderModel(
          id: order.id,
          itemName: order.itemName,
          quantity: order.quantity,
          ticketId: order.ticketId,
          status: 'delivered',
          orderedByUid: order.orderedByUid,
          orderedByName: order.orderedByName,
          orderedAt: order.orderedAt,
          deliveredAt: DateTime.now(),
          deliveryNotes: notes,
        );
        notifyListeners();
      }
    } else {
      await _firestore.collection('store_orders').doc(orderId).update({
        'status': 'delivered',
        'deliveredAt': Timestamp.now(),
        'deliveryNotes': notes,
      });
      await fetchOrders();
    }
  }
}
