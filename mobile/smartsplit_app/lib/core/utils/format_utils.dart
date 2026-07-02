import 'package:intl/intl.dart';

String formatCurrency(double amount, String currency) {
  final symbol = _currencySymbol(currency);
  final formatted = NumberFormat('#,##0.00').format(amount.abs());
  final sign = amount < 0 ? '-' : '';
  return '$sign$symbol$formatted';
}

String _currencySymbol(String currency) {
  switch (currency.toUpperCase()) {
    case 'INR':
      return '₹';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    case 'USD':
    default:
      return '\$';
  }
}

String greetingForTimeOfDay() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good Morning';
  if (hour < 17) return 'Good Afternoon';
  return 'Good Evening';
}
