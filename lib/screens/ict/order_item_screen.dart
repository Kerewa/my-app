import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/store_provider.dart';
class OrderItemScreen extends StatefulWidget {
  final String? prefilledItem;
  final String? associatedTicketId;
  const OrderItemScreen({
    super.key,
    this.prefilledItem,
    this.associatedTicketId,
  });
  @override
  State<OrderItemScreen> createState() => _OrderItemScreenState();
}
class _OrderItemScreenState extends State<OrderItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _itemController;
  final _quantityController = TextEditingController(text: '1');
  bool _isSubmitting = false;
  @override
  void initState() {
    super.initState();
    _itemController = TextEditingController(text: widget.prefilledItem ?? '');
  }
  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }
  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final storeProvider = Provider.of<StoreProvider>(context, listen: false);
    final user = authProvider.currentUser;
    try {
      await storeProvider.createOrder(
        itemName: _itemController.text.trim(),
        quantity: int.parse(_quantityController.text),
        ticketId: widget.associatedTicketId,
        orderedByUid: user?.uid ?? 'unknown',
        orderedByName: user?.name ?? 'ICT Staff',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Replacement item ordered successfully!'),
            backgroundColor: Colors.teal,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error ordering item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.teal[800]!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Replacement Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Request from Store',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueGrey),
              ),
              const Text(
                'Enter the replacement equipment or accessory details to order from the stores department.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              // Item Name
              TextFormField(
                controller: _itemController,
                decoration: InputDecoration(
                  labelText: 'Item / Electronic Device Name',
                  hintText: 'e.g., HP LaserJet Fuser Unit, CAT6 Patch Cord 3m, Laptop battery',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the item name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Quantity
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity Needed',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.format_list_numbered),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a quantity';
                  }
                  final qty = int.tryParse(value);
                  if (qty == null || qty <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Associated Ticket ID (Read-only if present)
              if (widget.associatedTicketId != null) ...[
                TextFormField(
                  initialValue: widget.associatedTicketId,
                  enabled: false,
                  decoration: InputDecoration(
                    labelText: 'Linked Ticket Reference',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    prefixIcon: const Icon(Icons.link),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Note: This order will remain linked to the ticket for accountability.',
                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.blueGrey),
                ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 24),
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'PLACE STORE ORDER',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
