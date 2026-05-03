import 'dart:convert';
import 'package:http/http.dart' as http;

/// Offline currency converter with 50+ currencies and cross-rates.
class CurrencyConverter {
  CurrencyConverter._();

  /// All rates relative to 1 USD
  static Map<String, double> _ratesFromUSD = {
    'USD': 1.0,
    'EUR': 0.9217,
    'GBP': 0.7912,
    'JPY': 155.82,
    'INR': 84.42,
    'PKR': 278.50,
    'BDT': 121.50,
    'CNY': 7.24,
    'AUD': 1.53,
    'CAD': 1.37,
    'CHF': 0.8795,
    'NZD': 1.68,
    'SGD': 1.34,
    'HKD': 7.82,
    'KRW': 1340.0,
    'SEK': 10.45,
    'NOK': 10.72,
    'DKK': 6.88,
    'ZAR': 18.20,
    'RUB': 91.50,
    'BRL': 5.05,
    'MXN': 17.15,
    'ARS': 870.0,
    'CLP': 920.0,
    'COP': 3950.0,
    'PEN': 3.72,
    'AED': 3.6725,
    'SAR': 3.75,
    'QAR': 3.64,
    'KWD': 0.3077,
    'BHD': 0.376,
    'OMR': 0.385,
    'EGP': 48.80,
    'TRY': 32.50,
    'THB': 35.20,
    'MYR': 4.72,
    'IDR': 15800.0,
    'PHP': 56.50,
    'VND': 24850.0,
    'TWD': 31.80,
    'PLN': 4.02,
    'CZK': 22.85,
    'HUF': 358.0,
    'RON': 4.59,
    'BGN': 1.80,
    'HRK': 6.95,
    'ILS': 3.65,
    'NGN': 1550.0,
    'KES': 153.0,
    'GHS': 14.50,
    'MAD': 10.05,
    'TND': 3.12,
    'LKR': 312.0,
    'NPR': 133.5,
    'MMK': 2100.0,
    'UAH': 41.20,
    'BTC': 0.0000105,
    'ETH': 0.000285,
  };

  /// Currency metadata: code → (name, symbol, flag emoji)
  static const Map<String, (String, String, String)> currencyMeta = {
    'USD': ('US Dollar', '\$', '🇺🇸'),
    'EUR': ('Euro', '€', '🇪🇺'),
    'GBP': ('British Pound', '£', '🇬🇧'),
    'JPY': ('Japanese Yen', '¥', '🇯🇵'),
    'INR': ('Indian Rupee', '₹', '🇮🇳'),
    'PKR': ('Pakistani Rupee', '₨', '🇵🇰'),
    'BDT': ('Bangladeshi Taka', '৳', '🇧🇩'),
    'CNY': ('Chinese Yuan', '¥', '🇨🇳'),
    'AUD': ('Australian Dollar', 'A\$', '🇦🇺'),
    'CAD': ('Canadian Dollar', 'C\$', '🇨🇦'),
    'CHF': ('Swiss Franc', 'CHF', '🇨🇭'),
    'NZD': ('New Zealand Dollar', 'NZ\$', '🇳🇿'),
    'SGD': ('Singapore Dollar', 'S\$', '🇸🇬'),
    'HKD': ('Hong Kong Dollar', 'HK\$', '🇭🇰'),
    'KRW': ('South Korean Won', '₩', '🇰🇷'),
    'SEK': ('Swedish Krona', 'kr', '🇸🇪'),
    'NOK': ('Norwegian Krone', 'kr', '🇳🇴'),
    'DKK': ('Danish Krone', 'kr', '🇩🇰'),
    'ZAR': ('South African Rand', 'R', '🇿🇦'),
    'RUB': ('Russian Ruble', '₽', '🇷🇺'),
    'BRL': ('Brazilian Real', 'R\$', '🇧🇷'),
    'MXN': ('Mexican Peso', '\$', '🇲🇽'),
    'ARS': ('Argentine Peso', '\$', '🇦🇷'),
    'CLP': ('Chilean Peso', '\$', '🇨🇱'),
    'COP': ('Colombian Peso', '\$', '🇨🇴'),
    'PEN': ('Peruvian Sol', 'S/', '🇵🇪'),
    'AED': ('UAE Dirham', 'د.إ', '🇦🇪'),
    'SAR': ('Saudi Riyal', '﷼', '🇸🇦'),
    'QAR': ('Qatari Riyal', '﷼', '🇶🇦'),
    'KWD': ('Kuwaiti Dinar', 'د.ك', '🇰🇼'),
    'BHD': ('Bahraini Dinar', '.د.ب', '🇧🇭'),
    'OMR': ('Omani Rial', '﷼', '🇴🇲'),
    'EGP': ('Egyptian Pound', 'E£', '🇪🇬'),
    'TRY': ('Turkish Lira', '₺', '🇹🇷'),
    'THB': ('Thai Baht', '฿', '🇹🇭'),
    'MYR': ('Malaysian Ringgit', 'RM', '🇲🇾'),
    'IDR': ('Indonesian Rupiah', 'Rp', '🇮🇩'),
    'PHP': ('Philippine Peso', '₱', '🇵🇭'),
    'VND': ('Vietnamese Dong', '₫', '🇻🇳'),
    'TWD': ('Taiwan Dollar', 'NT\$', '🇹🇼'),
    'PLN': ('Polish Zloty', 'zł', '🇵🇱'),
    'CZK': ('Czech Koruna', 'Kč', '🇨🇿'),
    'HUF': ('Hungarian Forint', 'Ft', '🇭🇺'),
    'RON': ('Romanian Leu', 'lei', '🇷🇴'),
    'BGN': ('Bulgarian Lev', 'лв', '🇧🇬'),
    'HRK': ('Croatian Kuna', 'kn', '🇭🇷'),
    'ILS': ('Israeli Shekel', '₪', '🇮🇱'),
    'NGN': ('Nigerian Naira', '₦', '🇳🇬'),
    'KES': ('Kenyan Shilling', 'KSh', '🇰🇪'),
    'GHS': ('Ghanaian Cedi', 'GH₵', '🇬🇭'),
    'MAD': ('Moroccan Dirham', 'MAD', '🇲🇦'),
    'TND': ('Tunisian Dinar', 'TND', '🇹🇳'),
    'LKR': ('Sri Lankan Rupee', 'Rs', '🇱🇰'),
    'NPR': ('Nepalese Rupee', 'Rs', '🇳🇵'),
    'MMK': ('Myanmar Kyat', 'K', '🇲🇲'),
    'UAH': ('Ukrainian Hryvnia', '₴', '🇺🇦'),
    'BTC': ('Bitcoin', '₿', '🪙'),
    'ETH': ('Ethereum', 'Ξ', '🪙'),
  };

  /// Convert [amount] from [from] currency to [to] currency.
  static double? convert(double amount, String from, String to) {
    final fromRate = _ratesFromUSD[from.toUpperCase()];
    final toRate = _ratesFromUSD[to.toUpperCase()];
    if (fromRate == null || toRate == null) return null;
    // from → USD → to
    final usd = amount / fromRate;
    return usd * toRate;
  }

  /// Get exchange rate: 1 [from] = ? [to]
  static double? getRate(String from, String to) =>
      convert(1.0, from, to);

  /// All currency codes
  static List<String> get allCodes => _ratesFromUSD.keys.toList();

  /// Popular currencies (shown first in pickers)
  static const List<String> popular = [
    'USD', 'EUR', 'GBP', 'JPY', 'INR', 'PKR', 'CNY',
    'AUD', 'CAD', 'AED', 'SAR', 'CHF', 'SGD', 'BTC',
  ];

  /// Format currency amount nicely
  static String format(double value, String code) {
    final meta = currencyMeta[code];
    final symbol = meta?.$2 ?? code;
    if (value.abs() >= 1e9) {
      return '$symbol${(value / 1e9).toStringAsFixed(2)}B';
    }
    if (value.abs() >= 1e6) {
      return '$symbol${(value / 1e6).toStringAsFixed(2)}M';
    }
    if (value.abs() >= 1e3) {
      // With commas
      final parts = value.toStringAsFixed(2).split('.');
      final intPart = parts[0];
      final decPart = parts[1];
      final buffer = StringBuffer();
      int count = 0;
      for (int i = intPart.length - 1; i >= 0; i--) {
        if (count > 0 && count % 3 == 0 && intPart[i] != '-') {
          buffer.write(',');
        }
        buffer.write(intPart[i]);
        count++;
      }
      return '$symbol${buffer.toString().split('').reversed.join()}.$decPart';
    }
    if (code == 'BTC' || code == 'ETH') {
      return '$symbol${value.toStringAsFixed(8)}';
    }
    return '$symbol${value.toStringAsFixed(2)}';
  }

  /// Fetch real-time exchange rates
  static Future<void> fetchRates() async {
    try {
      final response = await http.get(Uri.parse('https://api.exchangerate-api.com/v4/latest/USD'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;
        rates.forEach((key, value) {
          _ratesFromUSD[key] = (value as num).toDouble();
        });
      }
    } catch (e) {
      // Ignore errors, keep using offline/cached rates
    }
  }
}
