import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = Uri.parse('https://testing.rasmuspharmaceuticals.com/api/v1/auth/register');
  final body = {
    'name': 'Test User',
    'first_name': 'Test',
    'last_name': 'User',
    'email': 'test123456@example.com',
    'contact': '0700000000',
    'password': 'password123',
    'password_confirmation': 'password123',
    'region': 'Central',
    'address': 'home',
  };

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    body: jsonEncode(body),
  );

  print('Status code: ${response.statusCode}');
  print('Body: ${response.body}');
}
