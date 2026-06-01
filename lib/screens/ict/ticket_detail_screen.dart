import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../models/ticket_model.dart';
import 'order_item_screen.dart';
class TicketDetailScreen extends StatefulWidget {
  final TicketModel ticket;
  const TicketDetailScreen({super.key, required this.ticket});
  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}
class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _notesController = TextEditingController();
  bool _isUpdating = false;
  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
  void _acceptTicket() async {
    setState(() => _isUpdating = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ticketProvider = Provider.of<TicketProvider>(context, listen: false);
    final user = authProvider.currentUser;
    try {
      await ticketProvider.updateTicketStatus(
        widget.ticket.id,
        'in_progress',
        staffUid: user?.uid,
        staffName: user?.name,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket marked in progress.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }
  void _showResolveDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Resolve Ticket & Record Notes'),
          content: TextField(
            controller: _notesController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Resolution Notes / Actions Taken',
              hintText: 'e.g., Replaced printer fuser, tested ok.',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: _resolveTicket,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('SUBMIT RESOLUTION'),
            )
          ],
        );
      },
    );
  }
  void _resolveTicket() async {
    if (_notesController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter resolution notes'), backgroundColor: Colors.red),
      );
      return;
    }
    Navigator.of(context).pop(); // Close Dialog
    setState(() => _isUpdating = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ticketProvider = Provider.of<TicketProvider>(context, listen: false);
    final user = authProvider.currentUser;
    try {
      await ticketProvider.resolveTicket(
        ticketId: widget.ticket.id,
        resolvedByUid: user?.uid ?? 'unknown',
        resolvedByName: user?.name ?? 'ICT Staff',
        notes: _notesController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ticket resolved. Solved by: ${user?.name}'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(); // Back to Dashboard
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error resolving ticket: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final primaryColor = Colors.lightBlue[900]!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isUpdating
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status and Details Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ticket.category.toUpperCase(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey[600],
                          letterSpacing: 1.0,
                        ),
                      ),
                      Chip(
                        label: Text(
                          ticket.status.replaceAll('_', ' ').toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
                        ),
                        backgroundColor: ticket.status == 'resolved'
                            ? Colors.green
                            : ticket.status == 'in_progress'
                                ? Colors.blue
                                : Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    ticket.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  // Problem details card
                  Card(
                    color: Colors.grey[50],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('AFFECTED DEVICE:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(ticket.affectedDevice, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          const Text('PROBLEM DESCRIPTION:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(ticket.description, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // User report metadata
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(ticket.reportedByName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Department: ${ticket.reportedByDept}'),
                    trailing: Text(
                      '${ticket.reportedAt.day}/${ticket.reportedAt.month}/${ticket.reportedAt.year}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  if (ticket.status == 'pending') ...[
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _acceptTicket,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('ACCEPT TICKET / START WORK', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                  if (ticket.status == 'in_progress') ...[
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _showResolveDialog,
                        icon: const Icon(Icons.done_all),
                        label: const Text('MARK RESOLVED & RECORD NOTES', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 16),
                  // Order replacement link
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderItemScreen(
                              prefilledItem: ticket.affectedDevice,
                              associatedTicketId: ticket.id,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_cart_checkout),
                      label: const Text('ORDER STORE REPLACEMENT FOR THIS', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.teal[800],
                        side: BorderSide(color: Colors.teal[800]!),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}