import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl =
      "https://unsuperciliously-glial-brinda.ngrok-free.dev";

  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {
        "Content-Type": "application/json",
        "accept": "application/json",
      },
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["access_token"] != null) {
        return data["access_token"];
      } else {
        throw Exception("Token not found in response");
      }
    } else if (response.statusCode == 422) {
      throw Exception("Invalid email or password format");
    } else if (response.statusCode == 401) {
      throw Exception("Invalid email or password");
    } else {
      throw Exception("Login failed: ${response.body}");
    }
  }
}