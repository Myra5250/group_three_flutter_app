import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String baseUrl =
      'https://testing.rasmuspharmaceuticals.com/api/v1';

  static const double freeDeliveryThreshold = 100000;
  static const double standardDeliveryFee = 5000;

  static Future<Map<String, String>> authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, String> get publicHeaders => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
}
