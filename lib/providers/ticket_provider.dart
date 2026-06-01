import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket_model.dart';
class TicketProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<TicketModel> _tickets = [];
  bool _isLoading = false;
  bool _useMockMode = true;
  List<TicketModel> get tickets => _tickets;
  bool get isLoading => _isLoading;
  // Mock list of tickets
  final List<TicketModel> _mockTickets = [
    TicketModel(
      id: 'ticket_1',
      title: 'Finance Printer Jammed',
      description: 'The main HP LaserJet printer in Finance is displaying error code 50.4 and jammed.',
      category: 'Hardware',
      affectedDevice: 'Printer',
      status: 'pending',
      reportedByUid: 'dept_user_1',
      reportedByName: 'Jane Doe',
      reportedByDept: 'Finance',
      reportedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    TicketModel(
      id: 'ticket_2',
      title: 'ERP Portal Login Failure',
      description: 'Unable to login to the Athi Water ERP portal. Displays page not found.',
      category: 'Software',
      affectedDevice: 'Web Browser / Portal',
      status: 'in_progress',
      reportedByUid: 'dept_user_1',
      reportedByName: 'Jane Doe',
      reportedByDept: 'Finance',
      reportedAt: DateTime.now().subtract(const Duration(hours: 1)),
      resolvedByUid: 'ict_staff_1',
      resolvedByName: 'John Smith',
    ),
  ];
  void setMockMode(bool enabled) {
    _useMockMode = enabled;
    if (_useMockMode && _tickets.isEmpty) {
      _tickets = List.from(_mockTickets);
    }
    notifyListeners();
  }
  // Stream tickets (for real-time updates)
  Stream<List<TicketModel>> getTicketsStream() {
    if (_useMockMode) {
      return Stream.value(_tickets);
    } else {
      return _firestore
          .collection('tickets')
          .orderBy('reportedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return TicketModel.fromMap(doc.data(), doc.id);
        }).toList();
      });
    }
  }
  // Fetch tickets once
  Future<void> fetchTickets() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (_useMockMode) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_tickets.isEmpty) {
          _tickets = List.from(_mockTickets);
        }
      } else {
        QuerySnapshot snapshot = await _firestore
            .collection('tickets')
            .orderBy('reportedAt', descending: true)
            .get();
        _tickets = snapshot.docs.map((doc) {
          return TicketModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();
      }
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> createTicket({
    required String title,
    required String description,
    required String category,
    required String affectedDevice,
    required String reportedByUid,
    required String reportedByName,
    required String reportedByDept,
  }) async {
    final ticketMap = {
      'title': title,
      'description': description,
      'category': category,
      'affectedDevice': affectedDevice,
      'status': 'pending',
      'reportedByUid': reportedByUid,
      'reportedByName': reportedByName,
      'reportedByDept': reportedByDept,
      'reportedAt': Timestamp.now(),
      'resolvedByUid': null,
      'resolvedByName': null,
      'resolvedAt': null,
      'resolutionNotes': null,
    };
    if (_useMockMode) {
      final newTicket = TicketModel(
        id: 'mock_ticket_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        category: category,
        affectedDevice: affectedDevice,
        status: 'pending',
        reportedByUid: reportedByUid,
        reportedByName: reportedByName,
        reportedByDept: reportedByDept,
        reportedAt: DateTime.now(),
      );
      _tickets.insert(0, newTicket);
      notifyListeners();
    } else {
      await _firestore.collection('tickets').add(ticketMap);
      await fetchTickets();
    }
  }
  Future<void> updateTicketStatus(String ticketId, String status, {String? staffUid, String? staffName}) async {
    if (_useMockMode) {
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        final ticket = _tickets[index];
        _tickets[index] = TicketModel(
          id: ticket.id,
          title: ticket.title,
          description: ticket.description,
          category: ticket.category,
          affectedDevice: ticket.affectedDevice,
          status: status,
          reportedByUid: ticket.reportedByUid,
          reportedByName: ticket.reportedByName,
          reportedByDept: ticket.reportedByDept,
          reportedAt: ticket.reportedAt,
          resolvedByUid: staffUid ?? ticket.resolvedByUid,
          resolvedByName: staffName ?? ticket.resolvedByName,
          resolvedAt: ticket.resolvedAt,
          resolutionNotes: ticket.resolutionNotes,
        );
        notifyListeners();
      }
    } else {
      final updates = <String, dynamic>{'status': status};
      if (staffUid != null) updates['resolvedByUid'] = staffUid;
      if (staffName != null) updates['resolvedByName'] = staffName;
      await _firestore.collection('tickets').doc(ticketId).update(updates);
      await fetchTickets();
    }
  }
  Future<void> resolveTicket({
    required String ticketId,
    required String resolvedByUid,
    required String resolvedByName,
    required String notes,
  }) async {
    if (_useMockMode) {
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        final ticket = _tickets[index];
        _tickets[index] = TicketModel(
          id: ticket.id,
          title: ticket.title,
          description: ticket.description,
          category: ticket.category,
          affectedDevice: ticket.affectedDevice,
          status: 'resolved',
          reportedByUid: ticket.reportedByUid,
          reportedByName: ticket.reportedByName,
          reportedByDept: ticket.reportedByDept,
          reportedAt: ticket.reportedAt,
          resolvedByUid: resolvedByUid,
          resolvedByName: resolvedByName,
          resolvedAt: DateTime.now(),
          resolutionNotes: notes,
        );
        notifyListeners();
      }
    } else {
      await _firestore.collection('tickets').doc(ticketId).update({
        'status': 'resolved',
        'resolvedByUid': resolvedByUid,
        'resolvedByName': resolvedByName,
        'resolvedAt': Timestamp.now(),
        'resolutionNotes': notes,
      });
      await fetchTickets();
    }
  }
}
