import 'dart:ui';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'cryptoMarket': 'Crypto Market',
      'topCryptos': 'Top Cryptocurrencies',
      'marketCap': 'Market Cap',
      'high24': '24h High',
      'low24': '24h Low',
    },
    'hi': {
      'cryptoMarket': 'क्रिप्टो मार्केट',
      'topCryptos': 'शीर्ष क्रिप्टोकरेंसी',
      'marketCap': 'मार्केट कैप',
      'high24': '24 घंटे उच्च',
      'low24': '24 घंटे निम्न',
    },
    'es': {
      'cryptoMarket': 'Mercado Cripto',
      'topCryptos': 'Principales Criptomonedas',
      'marketCap': 'Capitalización',
      'high24': 'Máximo 24h',
      'low24': 'Mínimo 24h',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key]!;
  }
}