import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreen();
}

class _AdminOrderScreen extends State<AdminOrderScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _searchQuery = '';
  String _statusFilter = 'All';
  int? _sortColumnIndex;
  bool _sortAscending = true;

  final List<String> _statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Processing':
        return Colors.blue;
      case 'Shipped':
        return Colors.deepPurple;
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus, String userId) async {
    if (newStatus == 'Cancelled') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Confirm Cancellation'),
          content: const Text('Are you sure you want to cancel this order?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
          ],
        ),
      );

      if (confirm != true) return;

      try {
        await _firestore.collection('orders').doc(orderId).delete();
        await _firestore.collection('notifications').add({
          'userId': userId,
          'title': 'Order Cancelled',
          'body': 'Your order ($orderId) has been cancelled.',
          'orderId': orderId,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order cancelled successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to cancel order: $e')),
        );
      }
      return;
    }

    try {
      await _firestore.collection('orders').doc(orderId).update({'status': newStatus});
      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': 'Order Status Updated',
        'body': 'Your order ($orderId) has been updated to "$newStatus".',
        'orderId': orderId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order status updated!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  void _sort<T>(Comparable<T> Function(Map<String, dynamic> orderData) getField, int columnIndex, bool ascending, List<Map<String, dynamic>> orders) {
    orders.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending ? Comparable.compare(aValue, bValue) : Comparable.compare(bValue, aValue);
    });
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  // Summary Panel Widget
  Widget _buildSummaryPanel(List<Map<String, dynamic>> orders) {
    final totalOrders = orders.length;
    final totalRevenue = orders.fold<double>(0.0, (sum, o) => sum + ((o['totalPrice'] ?? 0.0) as double));
    final statusCounts = {for (var s in _statuses) s: 0};
    for (var o in orders) {
      final status = o['status'] ?? '';
      if (statusCounts.containsKey(status)) statusCounts[status] = statusCounts[status]! + 1;
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _summaryCard('Total Orders', totalOrders.toString(), Icons.list_alt, Colors.blue),
        _summaryCard('Total Revenue', '₱${totalRevenue.toStringAsFixed(2)}', Icons.monetization_on, Colors.green),
        ..._statuses.map((status) => _summaryCard(status, statusCounts[status].toString(), Icons.info, _getStatusColor(status))),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Orders Dashboard'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Search & Filter
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search by Order ID or User ID',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _statusFilter,
                  items: ['All', ..._statuses]
                      .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _statusFilter = value);
                  },
                )
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('orders').orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));

                  final ordersRaw = snapshot.data!.docs;
                  final List<Map<String, dynamic>> orders = ordersRaw.map((order) {
                    final data = order.data() as Map<String, dynamic>;
                    data['orderId'] = order.id;
                    return data;
                  }).where((order) {
                    final status = order['status'] ?? '';
                    final userId = (order['userId'] ?? '').toString().toLowerCase();
                    final orderId = (order['orderId'] ?? '').toString().toLowerCase();
                    return (_statusFilter == 'All' || status == _statusFilter) &&
                        (userId.contains(_searchQuery) || orderId.contains(_searchQuery));
                  }).toList();

                  return Column(
                    children: [
                      // Summary Panel
                      _buildSummaryPanel(orders),
                      const SizedBox(height: 12),
                      // Orders DataTable
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            sortAscending: _sortAscending,
                            sortColumnIndex: _sortColumnIndex,
                            columns: [
                              DataColumn(
                                label: const Text('Order ID'),
                                onSort: (i, asc) => _sort((o) => o['orderId'], i, asc, orders),
                              ),
                              DataColumn(
                                label: const Text('User'),
                                onSort: (i, asc) => _sort((o) => o['userId'], i, asc, orders),
                              ),
                              DataColumn(
                                label: const Text('Total'),
                                numeric: true,
                                onSort: (i, asc) => _sort((o) => o['totalPrice'] ?? 0.0, i, asc, orders),
                              ),
                              DataColumn(
                                label: const Text('Status'),
                                onSort: (i, asc) => _sort((o) => o['status'], i, asc, orders),
                              ),
                              DataColumn(
                                label: const Text('Date'),
                                onSort: (i, asc) {
                                  _sort((o) => (o['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0), i, asc, orders);
                                },
                              ),
                              const DataColumn(label: Text('Actions')),
                            ],
                            rows: List.generate(orders.length, (index) {
                              final order = orders[index];
                              final orderId = order['orderId'] ?? '';
                              final status = order['status'] ?? '';
                              final userId = order['userId'] ?? '';
                              final totalPrice = (order['totalPrice'] ?? 0.0) as double;
                              final Timestamp? timestamp = order['createdAt'];
                              final formattedDate = timestamp != null
                                  ? DateFormat('MMM dd, yyyy hh:mm a').format(timestamp.toDate())
                                  : 'No date';

                              return DataRow(cells: [
                                DataCell(Text(orderId)),
                                DataCell(Text(userId)),
                                DataCell(Text('₱${totalPrice.toStringAsFixed(2)}')),
                                DataCell(
                                  DropdownButton<String>(
                                    value: status,
                                    underline: const SizedBox(),
                                    items: _statuses.map((s) {
                                      return DropdownMenuItem(
                                        value: s,
                                        child: Row(
                                          children: [
                                            Icon(Icons.circle, size: 10, color: _getStatusColor(s)),
                                            const SizedBox(width: 6),
                                            Text(s),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      if (value != null && value != status) {
                                        _updateOrderStatus(orderId, value, userId);
                                      }
                                    },
                                  ),
                                ),
                                DataCell(Text(formattedDate)),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blueAccent),
                                    onPressed: () => _updateOrderStatus(orderId, status, userId),
                                  ),
                                ),
                              ]);
                            }),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
