import 'package:flutter/material.dart';
import '../models/coin_model.dart';
import '../services/api_service.dart';
import '../app_localization.dart';
import '../language_controller.dart';
import 'coin_detail_screen.dart';
import '../services/favorites_service.dart';
import 'watchlist_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isSearching = false;
  TextEditingController _searchController = TextEditingController();
  String searchQuery = "";

  List<Coin> coins = [];
  int page = 1;
  bool isLoading = false;
  int? expandedIndex;

  final ScrollController _controller = ScrollController();
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    fetchCoins();

    _controller.addListener(() {
      if (_controller.position.pixels == _controller.position.maxScrollExtent) {
        fetchCoins();
      }
    });
  }

  Future<void> fetchCoins() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      List<Coin> newCoins = await apiService.fetchCoins(page);

      setState(() {
        page++;
        coins.addAll(newCoins);
      });
    } catch (e) {
      print(e);
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // Prevent memory leak
    _searchController.dispose(); // ADD THIS LINE
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1B2A), // Dark background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Search coin...",
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
              )
            : Column(
                children: [
                  Text(
                    AppLocalizations(Locale(LanguageController.currentLanguage))
                        .translate('cryptoMarket'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    AppLocalizations(Locale(LanguageController.currentLanguage))
                        .translate('topCryptos'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
        actions: [
          /// 🔍 Search Icon (FIRST)
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (isSearching) {
                  searchQuery = "";
                  _searchController.clear();
                }
                isSearching = !isSearching;
              });
            },
          ),

          /// 🌍 Language Dropdown (SECOND)
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: Colors.black,
              icon: const Icon(Icons.language, color: Colors.white),
              value: LanguageController.currentLanguage,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    LanguageController.currentLanguage = value;
                  });
                }
              },
              items: const [
                DropdownMenuItem(
                  value: 'en',
                  child: Text(
                    'English',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                DropdownMenuItem(
                  value: 'hi',
                  child: Text(
                    'Hindi',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                DropdownMenuItem(
                  value: 'es',
                  child: Text(
                    'Spanish',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          /// ❤️ Watchlist Icon (THIRD)
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WatchlistScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _controller,
              itemCount: coins
                      .where((coin) =>
                          coin.name.toLowerCase().contains(searchQuery) ||
                          coin.symbol.toLowerCase().contains(searchQuery))
                      .length +
                  1, // +1 for loader
              itemBuilder: (context, index) {
                final filteredCoins = coins
                    .where((coin) =>
                        coin.name.toLowerCase().contains(searchQuery) ||
                        coin.symbol.toLowerCase().contains(searchQuery))
                    .toList();

                if (index < filteredCoins.length) {
                  final coin = filteredCoins[index];
                  final bool isPositive = coin.change >= 0;

                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          expandedIndex = expandedIndex == index ? null : index;
                        });
                      },
                      child: Card(
                        color: Color(0xFF1B263B),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Image.network(coin.image, width: 40),
                                  SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          coin.name,
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          coin.symbol.toUpperCase(),
                                          style: TextStyle(
                                              color: Colors.grey, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        "\$${coin.price}",
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "${coin.change.toStringAsFixed(2)}%",
                                        style: TextStyle(
                                          color: isPositive
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 8),

                                  /// ❤️ HEART ICON NOW AFTER PRICE
                                  FutureBuilder<bool>(
                                    future: FavoriteService.isFavorite(coin.id),
                                    builder: (context, snapshot) {
                                      final isFav = snapshot.data ?? false;

                                      return IconButton(
                                        icon: Icon(
                                          isFav
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color:
                                              isFav ? Colors.red : Colors.grey,
                                        ),
                                        onPressed: () async {
                                          await FavoriteService.toggleFavorite(
                                              coin.id);
                                          setState(() {});
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            AnimatedSize(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              child: expandedIndex == index
                                  ? Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Divider(color: Colors.grey),
                                          SizedBox(height: 8),
                                          Text(
                                            "${AppLocalizations(Locale(LanguageController.currentLanguage)).translate('marketCap')}: \$${coin.marketCap}",
                                            style: TextStyle(
                                                color: Colors.white70),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            "${AppLocalizations(Locale(LanguageController.currentLanguage)).translate('high24')}: \$${coin.high24}",
                                            style: TextStyle(
                                                color: Colors.greenAccent),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            "${AppLocalizations(Locale(LanguageController.currentLanguage)).translate('low24')}: \$${coin.low24}",
                                            style: TextStyle(
                                                color: Colors.redAccent),
                                          ),
                                          const SizedBox(height: 12),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        CoinDetailScreen(
                                                            coin: coin),
                                                  ),
                                                );
                                              },
                                              child: const Text(
                                                "View Details",
                                                style: TextStyle(
                                                    color: Colors.greenAccent),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  return Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: isLoading
                          ? CircularProgressIndicator(color: Colors.greenAccent)
                          : SizedBox(),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
