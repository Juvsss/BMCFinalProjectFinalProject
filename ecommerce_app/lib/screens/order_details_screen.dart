import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderDetailsScreen({super.key, required this.orderData});

  // Helper method to build a tile for each item in the order
  Widget _buildItemTile(Map<String, dynamic> item) {
    final String name = item['name'] ?? 'Unnamed Item';
    final double price = (item['price'] ?? 0.0).toDouble();
    final int quantity = (item['quantity'] ?? 1).toInt();
    final double total = price * quantity;
    final String imageUrl = item['imageUrl'] ?? ''; // Placeholder for product image URL

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.grey[200],
        backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
        child: imageUrl.isEmpty
            ? const Icon(Icons.shopping_bag_outlined, color: Colors.grey)
            : null,
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('Quantity: $quantity'),
      trailing: Text(
        '₱${total.toStringAsFixed(2)}',
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
    );
  }

  // Helper method for creating styled information rows
  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTotalsSection(double totalAmount, double vatAmount) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Subtotal:',
              '₱${totalAmount.toStringAsFixed(2)}',
            ),
            _buildInfoRow(
              'VAT (12%):',
              '₱${vatAmount.toStringAsFixed(2)}',
            ),
            const Divider(height: 20),
            _buildInfoRow(
              'Total Amount:',
              '₱${(totalAmount + vatAmount).toStringAsFixed(2)}',
              valueColor: Colors.deepPurple,
            ),
          ],
        ),
      ),
    );
  }


  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default: // Pending, Processing
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = orderData['items'] as List<dynamic>? ?? [];
    final timestamp = orderData['createdAt'];
    final formattedDate = timestamp != null
        ? DateFormat('MMM d, yyyy • h:mm a').format(timestamp.toDate())
        : 'Unknown Date';
    final String status = orderData['status'] ?? 'Pending';


    final double subtotal = items.fold(0.0, (sum, item) {
      final price = (item['price'] ?? 0.0).toDouble();
      final qty = (item['quantity'] ?? 1).toInt();
      return sum + (price * qty);
    });
    const double vatRate = 0.12;
    final double vatAmount = subtotal * vatRate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.replay_outlined),
            tooltip: 'Reorder',
            onPressed: () {
              // TODO: Implement reorder functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reorder button pressed!')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Order Information Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'High-End Tech Gadgets Shop',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Chip(
                        label: Text(status),
                        backgroundColor: _getStatusColor(status),
                        labelStyle: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Order Date: $formattedDate'),
                  Text('Order ID: ${orderData['id'] ?? 'N/A'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Items Ordered Card
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Items Ordered',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    return _buildItemTile(items[index]);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          // Shipping Information Card
          Card(
            margin: const EdgeInsets.symmetric(vertical: 16.0),
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shipping Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text('Mark Juvie Campos', style: TextStyle(fontWeight: FontWeight.w500)),
                  SizedBox(height: 4),
                  Text('298, T. Santiago\n Viente Reales, Valenzuela City, 54321'),
                  SizedBox(height: 4),
                  Text('09266536598'),
                ],
              ),
            ),
          ),

          // Financial Summary Section
          _buildTotalsSection(subtotal, vatAmount),
        ],
      ),
    );
  }
}