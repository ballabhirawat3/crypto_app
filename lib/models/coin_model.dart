class Coin {
  final String name;
  final String symbol;
  final String image;
  final double price;
  final double change;
  final double marketCap;
  final double high24;
  final double low24;

  Coin({
    required this.name,
    required this.symbol,
    required this.image,
    required this.price,
    required this.change,
    required this.marketCap,
    required this.high24,
    required this.low24,
  });

  factory Coin.fromJson(Map<String, dynamic> json) {
    return Coin(
      name: json['name'],
      symbol: json['symbol'],
      image: json['image'],
      price: json['current_price'].toDouble(),
      change: (json['price_change_percentage_24h'] ?? 0).toDouble(),
      // 🔥 NEW DATA FROM API
      marketCap: (json['market_cap'] ?? 0).toDouble(),
      high24: (json['high_24h'] ?? 0).toDouble(),
      low24: (json['low_24h'] ?? 0).toDouble(),
    );
  }
}