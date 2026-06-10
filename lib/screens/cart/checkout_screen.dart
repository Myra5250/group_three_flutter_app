import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_config.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../auth/login_screen.dart';
import '../orders/order_confirmation_screen.dart';

const _primary = Color(0xFF2E7D32);
const _textDark = Color(0xFF1A1A1A);
const _textLight = Color(0xFF757575);

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _orderService = OrderService();
  final _authService = AuthService();

  String _paymentMethod = 'mobile_money';
  bool _isPlacingOrder = false;

  static const _paymentOptions = [
    ('mobile_money', 'Mobile Money', 'MTN & Airtel'),
    ('flutterwave', 'Flutterwave', 'Card & bank transfer'),
    ('cash_on_delivery', 'Cash on Delivery', 'Pay when item arrives'),
  ];

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double _deliveryFee(double subtotal) =>
      subtotal >= ApiConfig.freeDeliveryThreshold
          ? 0.0
          : ApiConfig.standardDeliveryFee;

  String _formatPrice(double price) {
    return 'UGX ${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final loggedIn = await _authService.isLoggedIn();
    if (!loggedIn) {
      if (!mounted) return;
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (result != true && !await _authService.isLoggedIn()) return;
    }

    final cart = context.read<CartProvider>();
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty.')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    final result = await _orderService.placeOrder(
      items: cart.items
          .map((i) => {
                'product_id': int.parse(i.productId),
                'quantity': i.quantity,
              })
          .toList(),
      shippingAddress: _addressController.text.trim(),
      paymentMethod: _paymentMethod,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isPlacingOrder = false);

    if (result['success'] == true) {
      final subtotal = cart.totalPrice;
      final order = result['order'] as Order? ??
          Order(
            id: 0,
            orderNumber: '#${DateTime.now().millisecondsSinceEpoch}',
            status: 'pending',
            formattedTotal: _formatPrice(
              subtotal + _deliveryFee(subtotal),
            ),
            createdAt: DateTime.now().toString().split(' ').first,
            items: [],
            shippingAddress: _addressController.text.trim(),
            paymentMethod: _paymentMethod,
          );
      cart.clearCart();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(order: order),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] as String? ?? 'Failed to place order.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.w800, color: _textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          final subtotal = cart.totalPrice;
          final delivery = _deliveryFee(subtotal);
          final total = subtotal + delivery;

          return Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Delivery Address',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Enter your full delivery address',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().length < 5) {
                            return 'Please enter a valid delivery address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._paymentOptions.map((opt) {
                        final (value, title, subtitle) = opt;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: RadioListTile<String>(
                            title: Text(title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(subtitle,
                                style: const TextStyle(
                                    fontSize: 12, color: _textLight)),
                            value: value,
                            groupValue: _paymentMethod,
                            activeColor: _primary,
                            onChanged: (v) =>
                                setState(() => _paymentMethod = v!),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Order notes (optional)',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: Column(
                          children: [
                            _summaryRow('Subtotal', _formatPrice(subtotal)),
                            const SizedBox(height: 8),
                            _summaryRow(
                              'Delivery',
                              delivery == 0
                                  ? 'FREE'
                                  : _formatPrice(delivery),
                              valueColor:
                                  delivery == 0 ? _primary : _textDark,
                            ),
                            const Divider(height: 20),
                            _summaryRow(
                              'Total',
                              _formatPrice(total),
                              bold: true,
                              valueColor: _primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isPlacingOrder ? null : _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isPlacingOrder
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Place Order',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: _textDark,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 13,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
            color: valueColor ?? _textDark,
          ),
        ),
      ],
    );
  }
}
