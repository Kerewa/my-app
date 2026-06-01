// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../models/ticket_model.dart';
import '../auth/login_screen.dart';
import 'create_ticket_screen.dart';
class DepartmentDashboard extends StatefulWidget {
  const DepartmentDashboard({super.key});
  @override
  State<DepartmentDashboard> createState() => _DepartmentDashboardState();
}
class _DepartmentDashboardState extends State<DepartmentDashboard> {
  @override
  void initState() {
    super.initState();
    // Fetch tickets on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TicketProvider>(context, listen: false).fetchTickets();
    });
  }
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange[700]!;
      case 'in_progress':
        return Colors.blue[700]!;
      case 'resolved':
        return Colors.green[700]!;
      default:
        return Colors.grey;
    }
  }
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final ticketProvider = Provider.of<TicketProvider>(context);
    final user = authProvider.currentUser;
    final primaryColor = Colors.lightBlue[800]!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Department Dashboard', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            color: primaryColor.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${user?.name ?? 'Employee'}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                ),
                Text(
                  'Department: ${user?.department ?? 'General'}',
                  style: TextStyle(fontSize: 14, color: Colors.blueGrey[600], fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Text(
              'Your Support Requests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
          ),
          // Ticket List
          Expanded(
            child: StreamBuilder<List<TicketModel>>(
              stream: ticketProvider.getTicketsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !ticketProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Filter tickets by the current user's department or UID
                final userTickets = (snapshot.data ?? ticketProvider.tickets)
                    .where((ticket) => ticket.reportedByUid == user?.uid)
                    .toList();
                if (userTickets.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'No tickets logged yet',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the button below to report an ICT problem.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12.0),
                  itemCount: userTickets.length,
                  itemBuilder: (context, index) {
                    final ticket = userTickets[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(ticket.status).withOpacity(0.1),
                          child: Icon(
                            ticket.status == 'resolved'
                                ? Icons.check_circle_outline
                                : ticket.status == 'in_progress'
                                    ? Icons.pending_outlined
                                    : Icons.error_outline,
                            color: _getStatusColor(ticket.status),
                          ),
                        ),
                        title: Text(
                          ticket.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Category: ${ticket.category} | Device: ${ticket.affectedDevice}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(ticket.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ticket.status.replaceAll('_', ' ').toUpperCase(),
                            style: TextStyle(
                              color: _getStatusColor(ticket.status),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(),
                                const Text('Problem Description:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(height: 4),
                                Text(ticket.description, style: const TextStyle(fontSize: 14)),
                                const SizedBox(height: 12),
                                Text(
                                  'Reported on: ${ticket.reportedAt.day}/${ticket.reportedAt.month}/${ticket.reportedAt.year} at ${ticket.reportedAt.hour}:${ticket.reportedAt.minute.toString().padLeft(2, '0')}',
                                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                ),
                                if (ticket.status == 'resolved') ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.green[50],
                                      border: Border.all(color: Colors.green[100]!),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.check_circle, color: Colors.green[700], size: 18),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Resolved by: ${ticket.resolvedByName ?? 'ICT Staff'}',
                                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[900], fontSize: 13),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Resolution Details:\n${ticket.resolutionNotes ?? "No notes provided."}',
                                          style: TextStyle(fontSize: 13, color: Colors.green[900]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateTicketScreen()),
          );
        },
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('REPORT A PROBLEM', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}