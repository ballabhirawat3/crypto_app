import 'package:flutter/material.dart';
import '../models/coin_model.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import 'coin_detail_screen.dart';

class WatchlistScreen extends StatefulWidget {
  @override
  _WatchlistScreenState createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<Coin> favoriteCoins = [];
  bool isLoading = true;

  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    loadWatchlist();
  }

  Future<void> loadWatchlist() async {
    setState(() {
      isLoading = true;
    });

    try {
      final favoriteIds = await FavoriteService.getFavorites();

      // Fetch first page of coins (you can optimize later)
      final allCoins = await apiService.fetchCoins(1);

      favoriteCoins = allCoins
          .where((coin) => favoriteIds.contains(coin.id))
          .toList();
    } catch (e) {
      print(e);
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> removeFromWatchlist(String id) async {
    await FavoriteService.toggleFavorite(id);
    loadWatchlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Watchlist"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Colors.greenAccent,
        ),
      )
          : favoriteCoins.isEmpty
          ? const Center(
        child: Text(
          "No favorites added yet ❤️",
          style: TextStyle(color: Colors.white70),
        ),
      )
          : ListView.builder(
        itemCount: favoriteCoins.length,
        itemBuilder: (context, index) {
          final coin = favoriteCoins[index];
          final bool isPositive = coin.change >= 0;

          return Container(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Card(
              color: const Color(0xFF1B263B),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: Image.network(coin.image, width: 40),
                title: Text(
                  coin.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  coin.symbol.toUpperCase(),
                  style: const TextStyle(color: Colors.grey),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "\$${coin.price}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "${coin.change.toStringAsFixed(2)}%",
                      style: TextStyle(
                        color: isPositive
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CoinDetailScreen(coin: coin),
                    ),
                  );
                },
                onLongPress: () {
                  removeFromWatchlist(coin.id);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}