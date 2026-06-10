import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';
import 'api_config.dart';

class OrderService {
  Future<List<Order>> fetchOrders() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders'),
        headers: await ApiConfig.authHeaders(),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['data'] ?? data['orders'] ?? [];
        return list.map((e) => Order.fromJson(e)).toList();
      }
      throw Exception('Failed to load orders: ${response.statusCode}');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Order> fetchOrder(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders/$id'),
        headers: await ApiConfig.authHeaders(),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Order.fromJson(data['data'] ?? data);
      }
      throw Exception('Order not found');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> placeOrder({
    required List<Map<String, dynamic>> items,
    required String shippingAddress,
    String? paymentMethod,
    String? notes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders'),
        headers: await ApiConfig.authHeaders(),
        body: jsonEncode({
          'items': items,
          'shipping_address': shippingAddress,
          if (paymentMethod != null) 'payment_method': paymentMethod,
          if (notes != null) 'notes': notes,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final orderData = data['data'] ?? data['order'] ?? data;
        return {
          'success': true,
          'data': data,
          'order': orderData is Map<String, dynamic>
              ? Order.fromJson(orderData)
              : null,
        };
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Failed to place order.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error. Please check your connection.',
      };
    }
  }

  Future<Map<String, dynamic>> cancelOrder(int id) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/orders/$id/cancel'),
        headers: await ApiConfig.authHeaders(),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Order cancelled.',
        };
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Could not cancel order.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}
