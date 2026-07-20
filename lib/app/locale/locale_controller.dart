import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sync/drive/data/drive_config.dart';

/// Persisted preference key for the user's language override.
const String _kLocalePref = 'app.locale';

/// Languages HomeVault ships translations for. English is the template/base
/// locale and the fallback for any unsupported device language.
const List<Locale> kSupportedLocales = <Locale>[
  Locale('en'),
  Locale('pt'),
];

/// Controls the app's language.
///
/// State semantics:
/// * `null` → follow the device/system language (auto-detect). Flutter resolves
///   the device locale against [kSupportedLocales], falling back to English.
/// * a non-null [Locale] → user override applied immediately at runtime.
///
/// The override is read synchronously from the already-resolved
/// [sharedPreferencesProvider] so the very first build uses the correct
/// language with no flicker, and persisted across launches.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final code = prefs.getString(_kLocalePref);
    if (code == null || code.isEmpty) return null;
    return Locale(code);
  }

  /// Sets a language override (e.g. `Locale('pt')`) and persists it.
  Future<void> setLocale(Locale locale) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kLocalePref, locale.languageCode);
    state = Locale(locale.languageCode);
  }

  /// Clears the override so the app follows the device language again.
  Future<void> useSystem() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kLocalePref);
    state = null;
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);
