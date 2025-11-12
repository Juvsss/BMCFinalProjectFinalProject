import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';
import 'package:ecommerce_app/widgets/notification_icon.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        if (mounted) {
          setState(() {
            _userRole = doc.data()!['role'];
          });
        }
      }
    } catch (e) {
      print("Error fetching user role: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Colors.cyanAccent;
    const Color iconColor = Colors.cyanAccent;

    return Scaffold(
      // The body is now a CustomScrollView for more professional scroll effects
      body: CustomScrollView(
        slivers: [
          // ✨ DESIGN: A modern, floating app bar that hides and shows on scroll
          SliverAppBar(
            backgroundColor: const Color(0xFF121212).withOpacity(0.8),
            floating: true,
            pinned: false,
            elevation: 0,
            centerTitle: true,
            title: Image.asset(
              'assets/images/splash_logo.png',
              height: 40,
            ),
            actions: _buildAppBarActions(context, primaryColor, iconColor),
          ),

          // ✨ DESIGN: The main product grid, now inside a Sliver for efficiency
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator(color: primaryColor)),
                );
              }

              if (snapshot.hasError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white70)),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        'No products found. Add some in the Admin Panel!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ),
                  ),
                );
              }

              final products = snapshot.data!.docs;

              return SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75, // Adjust for a professional look
                  ),
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final productDoc = products[index];
                      final productData = productDoc.data() as Map<String, dynamic>;

                      return ProductCard(
                        productName: productData['name'],
                        price: productData['price'],
                        imageUrl: productData['imageUrl'],
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ProductDetailScreen(
                                productData: productData,
                                productId: productDoc.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                    childCount: products.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(context, primaryColor),
    );
  }

  // Helper method to keep the AppBar build logic clean
  List<Widget> _buildAppBarActions(BuildContext context, Color primaryColor, Color iconColor) {
    return [
      Consumer<CartProvider>(
        builder: (context, cart, child) {
          return Badge(
            label: Text(cart.itemCount.toString()),
            isLabelVisible: cart.itemCount > 0,
            backgroundColor: primaryColor,
            textColor: Colors.black,
            child: IconButton(
              icon: Icon(Icons.shopping_cart_outlined, color: iconColor),
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CartScreen()));
              },
            ),
          );
        },
      ),
      const NotificationIcon(),
      IconButton(
        icon: Icon(Icons.receipt_long_outlined, color: iconColor),
        tooltip: 'My Orders',
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderHistoryScreen()));
        },
      ),
      if (_userRole == 'admin')
        IconButton(
          icon: Icon(Icons.admin_panel_settings_outlined, color: iconColor),
          tooltip: 'Admin Panel',
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AdminPanelScreen()));
          },
        ),
      IconButton(
        icon: Icon(Icons.person_outline, color: iconColor),
        tooltip: 'Profile',
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ProfileScreen()));
        },
      ),
    ];
  }

  // Helper method for the Floating Action Button
  Widget? _buildFloatingActionButton(BuildContext context, Color primaryColor) {
    if (_userRole == 'user') {
      return StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('chats').doc(_currentUser!.uid).snapshots(),
        builder: (context, snapshot) {
          int unreadCount = 0;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data();
            if (data != null) {
              unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
            }
          }

          return Badge(
            label: Text('$unreadCount'),
            isLabelVisible: unreadCount > 0,
            backgroundColor: Colors.redAccent,
            textColor: Colors.white,
            child: FloatingActionButton.extended(
              backgroundColor: primaryColor,
              icon: const Icon(Icons.support_agent, color: Colors.black),
              label: const Text(
                'Contact Admin',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(chatRoomId: _currentUser!.uid),
                  ),
                );
              },
            ),
          );
        },
      );
    }
    return null; // No FAB for admin
  }
}