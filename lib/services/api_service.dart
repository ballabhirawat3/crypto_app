import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coin_model.dart';

class ApiService {
  Future<List<Coin>> fetchCoins(int page) async {
    final url =
        "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&per_page=20&page=$page";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => Coin.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load data");
    }
  }
}