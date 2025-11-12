import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/order_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// An enum to represent our different payment methods
enum PaymentMethod { card, gcash, bank }

class PaymentScreen extends StatefulWidget {
  final double totalAmount;

  const PaymentScreen({super.key, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // State variables
  PaymentMethod _selectedMethod = PaymentMethod.card; // Default to card
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>(); // Key for the credit card form

  // Controllers for the credit card form fields
  final _cardNumberController = TextEditingController();
  final _cardHolderNameController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    // Dispose controllers to free up resources
    _cardNumberController.dispose();
    _cardHolderNameController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    // For card payments, first validate the form
    if (_selectedMethod == PaymentMethod.card) {
      if (!_formKey.currentState!.validate()) {
        return; // If form is not valid, do not proceed
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // --- MOCK API CALL ---
      await Future.delayed(const Duration(seconds: 3));

      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      await cartProvider.placeOrder();
      await cartProvider.clearCart();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- COLOR THEME DEFINITION ---
    const Color primaryColor = Colors.cyan;
    const Color backgroundColor = Colors.black;
    final Color cardBackgroundColor = Colors.grey[900]!;
    const Color textColor = Colors.white;
    const Color secondaryTextColor = Colors.white70;

    const double shippingFee = 99.00;
    final double finalTotal = widget.totalAmount + shippingFee;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Confirm Payment'),
        backgroundColor: Colors.transparent, // Transparent for seamless look
        foregroundColor: textColor,
        elevation: 0,
      ),
      bottomNavigationBar: _buildPayNowButton(finalTotal, primaryColor),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Section 1: Order Summary Card
            _buildOrderSummaryCard(widget.totalAmount, shippingFee, finalTotal,
                cardBackgroundColor, textColor, secondaryTextColor, primaryColor),
            const SizedBox(height: 24),

            // Section 2: Payment Method Selection
            Text(
              'Select Payment Method',
              style: TextStyle(
                  color: textColor, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildPaymentOption(
              title: 'Credit/Debit Card',
              icon: Icons.credit_card,
              method: PaymentMethod.card,
              primaryColor: primaryColor,
            ),
            const SizedBox(height: 12),
            _buildPaymentOption(
              title: 'GCash',
              icon: Icons.phone_android,
              method: PaymentMethod.gcash,
              primaryColor: primaryColor,
            ),
            const SizedBox(height: 12),
            _buildPaymentOption(
              title: 'Bank Transfer',
              icon: Icons.account_balance,
              method: PaymentMethod.bank,
              primaryColor: primaryColor,
            ),
            const SizedBox(height: 24),

            // Section 3: Conditional Form/Instructions
            const Divider(color: Colors.grey),
            const SizedBox(height: 16),
            _buildConditionalPaymentDetails(textColor, primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard(double subtotal, double shipping, double total,
      Color cardBg, Color text, Color secondaryText, Color primary) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', subtotal, text, secondaryText),
          const SizedBox(height: 8),
          _summaryRow('Shipping Fee', shipping, text, secondaryText),
          const Divider(height: 24, color: Colors.grey),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount',
                  style: TextStyle(
                      color: text, fontSize: 16, fontWeight: FontWeight.bold)),
              Text('₱${total.toStringAsFixed(2)}',
                  style: TextStyle(
                      color: primary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, double amount, Color text, Color secondaryText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: secondaryText)),
        Text('₱${amount.toStringAsFixed(2)}', style: TextStyle(color: text)),
      ],
    );
  }

  Widget _buildPaymentOption(
      {required String title,
        required IconData icon,
        required PaymentMethod method,
        required Color primaryColor}) {
    final bool isSelected = _selectedMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.1) : Colors.grey[850],
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? primaryColor : Colors.white70),
            const SizedBox(width: 16),
            Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500)),
            const Spacer(),
            if (isSelected) Icon(Icons.check_circle, color: primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionalPaymentDetails(Color textColor, Color primaryColor) {
    switch (_selectedMethod) {
      case PaymentMethod.card:
        return _buildCardForm(textColor, primaryColor);
      case PaymentMethod.gcash:
        return _buildInfoMessage(
            'You will be redirected to the GCash app to complete your payment.',
            primaryColor);
      case PaymentMethod.bank:
        return _buildInfoMessage(
            'Instructions for bank transfer will be shown on the next screen.',
            primaryColor);
      default:
        return Container();
    }
  }

  Widget _buildCardForm(Color textColor, Color primaryColor) {
    // Custom InputDecoration for dark theme
    final inputDecoration = InputDecoration(
      labelStyle: const TextStyle(color: Colors.grey),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enter Card Details',
              style: TextStyle(
                  color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cardNumberController,
            decoration: inputDecoration.copyWith(labelText: 'Card Number'),
            keyboardType: TextInputType.number,
            style: TextStyle(color: textColor),
            validator: (v) => v!.isEmpty || v.length < 16 ? 'Enter a valid card number' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _cardHolderNameController,
            decoration: inputDecoration.copyWith(labelText: 'Card Holder Name'),
            style: TextStyle(color: textColor),
            validator: (v) => v!.isEmpty ? 'Enter the name on the card' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryDateController,
                  decoration: inputDecoration.copyWith(labelText: 'Expiry Date (MM/YY)'),
                  keyboardType: TextInputType.datetime,
                  style: TextStyle(color: textColor),
                  validator: (v) => v!.isEmpty ? 'Enter expiry date' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  decoration: inputDecoration.copyWith(labelText: 'CVV'),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  style: TextStyle(color: textColor),
                  validator: (v) => v!.isEmpty || v.length < 3 ? 'Enter CVV' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoMessage(String message, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: primaryColor),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: primaryColor),
          const SizedBox(width: 16),
          Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  Widget _buildPayNowButton(double total, Color primaryColor) {
    return Container(
      color: Colors.black, // Ensure background is black
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: primaryColor,
          foregroundColor: Colors.black, // Black text for high contrast
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _isLoading ? null : _processPayment,
        child: _isLoading
            ? const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
        )
            : Text('Pay Now (₱${total.toStringAsFixed(2)})',
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}