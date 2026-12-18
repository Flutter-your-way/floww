import 'package:floww/config/utils/formatters/number_formatter.dart';

import 'package:floww/config/constants/app_subscription.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static const int _centsPerUnit = 100;
  static const int _centDigits = 2;

  static const Map<String, String> _symbols = {
    'INR': '₹',
    'USD': r'$',
    'EUR': '€',
    'GBP': '£',
    'JPY': '¥',
    'CNY': '¥',
    'KRW': '₩',
    'AUD': r'A$',
    'CAD': r'C$',
    'NZD': r'NZ$',
    'SGD': r'S$',
    'HKD': r'HK$',
    'AED': 'AED ',
    'BRL': r'R$',
    'TRY': '₺',
    'RUB': '₽',
    'PHP': '₱',
    'NGN': '₦',
    'VND': '₫',
    'THB': '฿',
    'ILS': '₪',
    'PKR': 'Rs ',
    'IDR': 'Rp ',
    'ZAR': 'R ',
    'CHF': 'CHF ',
  };

  static const Set<String> _wholeUnitCurrencies = {
    'INR',
    'JPY',
    'KRW',
    'IDR',
    'VND',
    'PKR',
    'HUF',
    'CLP',
    'COP',
    'TWD',
    'NGN',
    'LKR',
    'BDT',
    'KZT',
    'UGX',
    'TZS',
    'ISK',
  };

  static const Set<String> _lakhGroupedCurrencies = {'INR', 'NPR'};

  static final RegExp _numberPattern = RegExp(
    r'\d(?:[\d.,\s   '
    "'"
    r'’]*\d)?',
  );

  static final RegExp _separatorPattern = RegExp(
    r'[.,\s   '
    "'"
    r'’]',
  );

  static String likeStore(
    num amount,
    String currency, {
    required String? storeLabel,
  }) {
    final code = _codeOf(currency);
    final label = storeLabel?.trim() ?? '';
    final match = _numberPattern.firstMatch(label);
    if (match == null) return forCurrency(_rounded(amount, code), code);

    final number = match.group(0)!;
    final separators = _separatorPattern
        .allMatches(number)
        .map((m) => m.group(0)!)
        .toList();
    final decimalSeparator = _decimalSeparatorOf(number, separators);
    final groupCandidates = separators.where((s) => s != decimalSeparator);
    final groupSeparator = groupCandidates.isNotEmpty
        ? groupCandidates.first
        : (decimalSeparator == ',' ? '.' : ',');
    final decimals = _wholeUnitCurrencies.contains(code)
        ? 0
        : (decimalSeparator == null ? 0 : _centDigits);

    final formatted = _formatNumber(
      amount,
      decimals: decimals,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator ?? '.',
      lakhGrouping: _lakhGroupedCurrencies.contains(code),
    );

    return '${label.substring(0, match.start)}$formatted'
        '${label.substring(match.end)}';
  }

  static num _rounded(num amount, String code) =>
      _wholeUnitCurrencies.contains(code) ? amount.round() : amount;

  static String? _decimalSeparatorOf(String number, List<String> separators) {
    if (separators.isEmpty) return null;
    final last = separators.last;
    if (last != '.' && last != ',') return null;
    final tail = number.substring(number.lastIndexOf(last) + 1);
    return tail.length <= _centDigits ? last : null;
  }

  static String _formatNumber(
    num amount, {
    required int decimals,
    required String groupSeparator,
    required String decimalSeparator,
    required bool lakhGrouping,
  }) {
    final fixed = amount.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final whole = _groupDigits(
      parts.first,
      groupSeparator,
      lakhGrouping: lakhGrouping,
    );
    final sign = amount < 0 ? '-' : '';
    if (decimals == 0) return '$sign$whole';
    return '$sign$whole$decimalSeparator${parts.last}';
  }

  static String _groupDigits(
    String digits,
    String separator, {
    required bool lakhGrouping,
  }) {
    if (digits.length <= 3) return digits;
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final step = lakhGrouping ? 2 : 3;
    final groups = <String>[];
    for (var end = head.length; end > 0; end -= step) {
      groups.insert(0, head.substring(end - step < 0 ? 0 : end - step, end));
    }
    return '${groups.join(separator)}$separator$tail';
  }

  static String forCurrency(num amount, String currency) {
    final symbol = _symbols[_codeOf(currency)];
    if (symbol != null) return '$symbol${amountLabel(amount)}';
    return withCode(amount, currency);
  }

  static String withCode(num amount, String currency) =>
      '${_codeOf(currency)} ${amountLabel(amount)}';

  static String _codeOf(String currency) => currency.trim().isEmpty
      ? AppSubscription.defaultCurrency
      : currency.trim().toUpperCase();

  static String amountLabel(num amount) {
    final cents = (amount * _centsPerUnit).round();
    final whole = cents ~/ _centsPerUnit;
    final fraction = (cents % _centsPerUnit).abs();
    final grouped = NumberFormatter.grouped(whole);
    if (fraction == 0) return grouped;
    return '$grouped.${fraction.toString().padLeft(_centDigits, '0')}';
  }
}
