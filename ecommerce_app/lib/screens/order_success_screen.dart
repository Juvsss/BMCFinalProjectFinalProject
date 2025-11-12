import 'package:ecommerce_app/screens/home_screen.dart';
import 'package:flutter/material.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Colors.cyan;
    final Color textColor = Colors.white;
    final Color secondaryTextColor = Colors.white70;
    final Color backgroundColor = Colors.black;
    final Color cardBackgroundColor = Colors.grey[900]!;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Order Placed!'),
        automaticallyImplyLeading: false,
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: textColor, // Text sa AppBar ay puti
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Icon(
                Icons.check_circle_outline,
                color: primaryColor, // Pinalitan ng cyan
                size: 100,
              ),
              const SizedBox(height: 20),
              Text(
                'Thank You for Your Order!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor, // Pinalitan ng puti
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Your order has been placed and is being processed.',
                style: TextStyle(
                  fontSize: 16,
                  color: secondaryTextColor, // Pinalitan ng light white
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              _buildOrderSummary(
                  cardBackgroundColor, textColor, secondaryTextColor),
              const SizedBox(height: 20),
              _buildDeliveryDetails(primaryColor, textColor),
              const SizedBox(height: 40),
              _buildActionButtons(context, primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(
      Color backgroundColor, Color textColor, Color secondaryTextColor) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: backgroundColor, // Background para sa card
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 10),
          const Divider(color: Colors.grey),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order Number:',
                  style: TextStyle(fontSize: 16, color: secondaryTextColor)),
              Text('#123456789',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Items:',
                  style: TextStyle(fontSize: 16, color: secondaryTextColor)),
              Text('3',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:',
                  style: TextStyle(fontSize: 16, color: secondaryTextColor)),
              Text('\$150.00',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryDetails(Color primaryColor, Color textColor) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping_outlined, color: primaryColor), // Cyan icon
            const SizedBox(width: 10),
            Text(
              'Estimated Delivery:',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'November 15, 2025',
          style: TextStyle(fontSize: 16, color: textColor),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, Color primaryColor) {
    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            backgroundColor: primaryColor, // Cyan background
            foregroundColor: Colors.black, // Itim na text para sa contrast
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            // Placeholder for track order functionality
          },
          icon: const Icon(Icons.track_changes),
          label: const Text('Track Your Order',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            foregroundColor: primaryColor, // Cyan text
            side: BorderSide(color: primaryColor, width: 2), // Cyan border
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (Route<dynamic> route) => false,
            );
          },
          child: const Text('Continue Shopping',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}