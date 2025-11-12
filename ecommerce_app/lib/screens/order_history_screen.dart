import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/widgets/order_card.dart';
import 'package:ecommerce_app/screens/order_details_screen.dart';

// --- For state management of the filter ---
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {

  String _selectedStatusFilter = 'All';


  Widget _buildFilterChip(String status) {
    final bool isSelected = _selectedStatusFilter == status;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ChoiceChip(
        label: Text(status),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedStatusFilter = status;
            });
          }
        },
        selectedColor: Theme.of(context).primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
        ),
        backgroundColor: Colors.grey[200],
        shape: StadiumBorder(),
      ),
    );
  }


  Query _buildFirestoreQuery(String userId) {
    Query query = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: userId);


    if (_selectedStatusFilter != 'All') {
      query = query.where('status', isEqualTo: _selectedStatusFilter);
    }


    return query.orderBy('createdAt', descending: true);
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search functionality to be added!')),
              );
            },
          ),
        ],
      ),
      body: user == null
          ? const Center(
        child: Text('Please log in to see your orders.'),
      )
          : Column(
        children: [
          // --- 4. Filter Chips UI ---
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('Pending'),
                _buildFilterChip('Processing'),
                _buildFilterChip('Shipped'),
                _buildFilterChip('Delivered'),
                _buildFilterChip('Cancelled'),
              ],
            ),
          ),


          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildFirestoreQuery(user.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text("Loading Orders..."),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Something went wrong: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long, color: Colors.grey, size: 80),
                        const SizedBox(height: 16),
                        Text(
                          _selectedStatusFilter == 'All'
                              ? 'You have no orders yet.'
                              : 'No orders found with status: $_selectedStatusFilter',
                          style: const TextStyle(fontSize: 18, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                final orderDocs = snapshot.data!.docs;

                // --- 6. Wrapped with RefreshIndicator ---
                return RefreshIndicator(
                  onRefresh: () async {
                    // This state change can force a rebuild if needed,
                    // but Firestore streams update automatically.
                    // Mainly for user feedback.
                    setState(() {});
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: orderDocs.length,
                    itemBuilder: (context, index) {
                      final orderData = orderDocs[index].data() as Map<String, dynamic>;
                      final orderId = orderDocs[index].id;

                      // Combine document ID with data
                      final fullOrderData = {
                        ...orderData,
                        'id': orderId,
                      };

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              // Make sure you are navigating to the enhanced details screen
                              builder: (_) => OrderDetailsScreen(orderData: fullOrderData),
                            ),
                          );
                        },
                        child: OrderCard(orderData: fullOrderData),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}