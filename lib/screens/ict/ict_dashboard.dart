// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/store_provider.dart';
import '../../models/ticket_model.dart';
import '../../models/order_model.dart';
import '../auth/login_screen.dart';
import 'ticket_detail_screen.dart';
import 'order_item_screen.dart';
class IctDashboard extends StatefulWidget {
  const IctDashboard({super.key});
  @override
  State<IctDashboard> createState() => _IctDashboardState();
}
class _IctDashboardState extends State<IctDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TicketProvider>(context, listen: false).fetchTickets();
      Provider.of<StoreProvider>(context, listen: false).fetchOrders();
    });
  }
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
  void _markOrderAsDelivered(OrderModel order) {
    final storeProvider = Provider.of<StoreProvider>(context, listen: false);
    final notesController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Record Delivery for:\n${order.itemName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Quantity: ${order.quantity}'),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Delivery / Storage Notes',
                  hintText: 'e.g., Stored in server room, serial number...',
                  border: OutlineInputBorder(),
                ),
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () async {
                await storeProvider.deliverOrder(
                  orderId: order.id,
                  notes: notesController.text.trim().isEmpty 
                      ? 'Item delivered and recorded.' 
                      : notesController.text.trim(),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Delivery recorded successfully.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.of(context).pop();
                }
              },
              child: const Text('RECORD DELIVERY'),
            )
          ],
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final ticketProvider = Provider.of<TicketProvider>(context);
    final storeProvider = Provider.of<StoreProvider>(context);
    final primaryColor = Colors.lightBlue[900]!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ICT Staff Dashboard', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: primaryColor,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.lightBlue[200],
          indicatorColor: Colors.cyan,
          tabs: const [
            Tab(icon: Icon(Icons.assignment), text: 'Tickets'),
            Tab(icon: Icon(Icons.shopping_cart), text: 'Store Orders'),
            Tab(icon: Icon(Icons.history), text: 'Resolved'),
          ],
        ),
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
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: ACTIVE TICKETS
          StreamBuilder<List<TicketModel>>(
            stream: ticketProvider.getTicketsStream(),
            builder: (context, snapshot) {
              final activeTickets = (snapshot.data ?? ticketProvider.tickets)
                  .where((t) => t.status != 'resolved')
                  .toList();
              if (activeTickets.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 64, color: Colors.green[200]),
                      const SizedBox(height: 16),
                      Text('No active help desk tickets!', style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: activeTickets.length,
                itemBuilder: (context, index) {
                  final ticket = activeTickets[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      title: Text(ticket.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Dept: ${ticket.reportedByDept} | Reported by: ${ticket.reportedByName}'),
                          Text('Device: ${ticket.affectedDevice}', style: const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(ticket.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          ticket.status.toUpperCase(),
                          style: TextStyle(color: _getStatusColor(ticket.status), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TicketDetailScreen(ticket: ticket),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
          
          // TAB 2: STORE ORDERS
          StreamBuilder<List<OrderModel>>(
            stream: storeProvider.getOrdersStream(),
            builder: (context, snapshot) {
              final orders = snapshot.data ?? storeProvider.orders;
              if (orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('No replacement orders requested', style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final isPending = order.status == 'ordered';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  order.itemName,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (isPending ? Colors.orange : Colors.green).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  order.status.toUpperCase(),
                                  style: TextStyle(
                                    color: isPending ? Colors.orange[800] : Colors.green[800],
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Quantity requested: ${order.quantity}', style: const TextStyle(fontSize: 13)),
                          Text('Ordered by: ${order.orderedByName} on ${order.orderedAt.day}/${order.orderedAt.month}/${order.orderedAt.year}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          if (!isPending && order.deliveredAt != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green[100]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Delivered on: ${order.deliveredAt!.day}/${order.deliveredAt!.month}/${order.deliveredAt!.year}',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[900], fontSize: 12),
                                  ),
                                  Text(
                                    'Delivery Notes: ${order.deliveryNotes}',
                                    style: TextStyle(color: Colors.green[900], fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (isPending) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _markOrderAsDelivered(order),
                                icon: const Icon(Icons.local_shipping_outlined),
                                label: const Text('RECORD DELIVERY / RECEIVED', style: TextStyle(fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          
          // TAB 3: RESOLVED TICKETS
          StreamBuilder<List<TicketModel>>(
            stream: ticketProvider.getTicketsStream(),
            builder: (context, snapshot) {
              final resolvedTickets = (snapshot.data ?? ticketProvider.tickets)
                  .where((t) => t.status == 'resolved')
                  .toList();
              if (resolvedTickets.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('No tickets resolved yet.', style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: resolvedTickets.length,
                itemBuilder: (context, index) {
                  final ticket = resolvedTickets[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ExpansionTile(
                      leading: Icon(Icons.check_circle, color: Colors.green[700]),
                      title: Text(ticket.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Resolved by: ${ticket.resolvedByName} | Dept: ${ticket.reportedByDept}'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Problem: ${ticket.description}', style: const TextStyle(fontSize: 13)),
                              const SizedBox(height: 8),
                              const Divider(),
                              Text(
                                'Resolution Notes:',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[900], fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ticket.resolutionNotes ?? 'No notes.',
                                style: TextStyle(color: Colors.green[900], fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Fixed on: ${ticket.resolvedAt?.day}/${ticket.resolvedAt?.month}/${ticket.resolvedAt?.year}',
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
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
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OrderItemScreen()),
          );
        },
        backgroundColor: Colors.teal[700],
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
        label: const Text('ORDER STORE REPLACEMENT', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}
