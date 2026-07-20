import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../features/sync/drive/data/drive_config.dart';

/// Persisted preference key for the user's currency override.
const String _kCurrencyPref = 'app.currency';

/// Default currency used until the user picks one (HomeVault's primary market).
const String kDefaultCurrencyCode = 'EUR';

/// A selectable currency: its ISO 4217 code plus the symbol shown in pickers.
class CurrencyOption {
  const CurrencyOption(this.code, this.symbol);

  final String code;
  final String symbol;
}

/// Main world currencies offered in Settings. The stored value is the ISO code;
/// the symbol is resolved at format time so amounts stay locale-correct.
const List<CurrencyOption> kSupportedCurrencies = <CurrencyOption>[
  CurrencyOption('EUR', '€'),
  CurrencyOption('USD', r'$'),
  CurrencyOption('GBP', '£'),
  CurrencyOption('BRL', r'R$'),
  CurrencyOption('CHF', 'CHF'),
  CurrencyOption('JPY', '¥'),
  CurrencyOption('CNY', '¥'),
  CurrencyOption('CAD', r'C$'),
  CurrencyOption('AUD', r'A$'),
  CurrencyOption('INR', '₹'),
  CurrencyOption('MXN', r'$'),
  CurrencyOption('ZAR', 'R'),
  CurrencyOption('AOA', 'Kz'),
];

/// Controls the currency used across the app (dashboard, items, exports).
///
/// The selection is read synchronously from the already-resolved
/// [sharedPreferencesProvider] so the first build uses the correct currency and
/// it is persisted across launches.
class CurrencyController extends Notifier<String> {
  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final code = prefs.getString(_kCurrencyPref);
    if (code == null || code.isEmpty) return kDefaultCurrencyCode;
    return code;
  }

  /// Sets and persists the active currency (ISO 4217 code, e.g. `USD`).
  Future<void> setCurrency(String code) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kCurrencyPref, code);
    state = code;
  }
}

final currencyCodeProvider =
    NotifierProvider<CurrencyController, String>(CurrencyController.new);

/// Builds a currency formatter for [code]. Centralized so every screen and the
/// PDF/Excel exports format money identically.
NumberFormat currencyFormatFor(String code, [String? localeName]) =>
    NumberFormat.simpleCurrency(locale: localeName, name: code);

/// The active currency formatter, rebuilt whenever the selection changes.
final currencyFormatProvider = Provider<NumberFormat>(
    (ref) => currencyFormatFor(ref.watch(currencyCodeProvider)));
