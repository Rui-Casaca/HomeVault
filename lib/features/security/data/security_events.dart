import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local, non-sensitive security event types. No PINs, passwords, keys or
/// biometric data are ever recorded.
enum SecurityEventType {
  appLockEnabled,
  appLockDisabled,
  pinChanged,
  biometricEnabled,
  biometricDisabled,
  failedUnlock,
  unlocked,
  backupRestorePerformed,
  backupInspected,
  securityReset;

  String get value => name;

  String get label {
    switch (this) {
      case SecurityEventType.appLockEnabled:
        return 'App lock enabled';
      case SecurityEventType.appLockDisabled:
        return 'App lock disabled';
      case SecurityEventType.pinChanged:
        return 'PIN changed';
      case SecurityEventType.biometricEnabled:
        return 'Biometric enabled';
      case SecurityEventType.biometricDisabled:
        return 'Biometric disabled';
      case SecurityEventType.failedUnlock:
        return 'Failed unlock attempt';
      case SecurityEventType.unlocked:
        return 'App unlocked';
      case SecurityEventType.backupRestorePerformed:
        return 'Backup restore performed';
      case SecurityEventType.backupInspected:
        return 'Backup inspected';
      case SecurityEventType.securityReset:
        return 'App lock reset';
    }
  }
}

class SecurityEvent {
  const SecurityEvent({required this.type, required this.at});

  final SecurityEventType type;
  final DateTime at;

  Map<String, dynamic> toJson() =>
      {'type': type.value, 'at': at.toIso8601String()};

  static SecurityEvent? fromJson(Map<String, dynamic> json) {
    final type = SecurityEventType.values
        .where((t) => t.value == json['type'])
        .cast<SecurityEventType?>()
        .firstWhere((t) => t != null, orElse: () => null);
    final at = DateTime.tryParse(json['at'] as String? ?? '');
    if (type == null || at == null) return null;
    return SecurityEvent(type: type, at: at);
  }
}

/// Append-only ring buffer of recent security events, persisted in
/// shared_preferences (deliberately not a Drift table to avoid a migration for
/// a low-value, optional feature). Keeps only the newest [_maxEvents].
class SecurityEventLog {
  static const String _key = 'security.events';
  static const int _maxEvents = 50;

  Future<void> record(SecurityEventType type) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    list.add(jsonEncode(
        SecurityEvent(type: type, at: DateTime.now()).toJson()));
    if (list.length > _maxEvents) {
      list.removeRange(0, list.length - _maxEvents);
    }
    await prefs.setStringList(_key, list);
  }

  Future<List<SecurityEvent>> recent() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    final events = <SecurityEvent>[];
    for (final raw in list) {
      try {
        final event =
            SecurityEvent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        if (event != null) events.add(event);
      } catch (_) {
        // Skip malformed entries.
      }
    }
    return events.reversed.toList(); // newest first
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final securityEventLogProvider =
    Provider<SecurityEventLog>((ref) => SecurityEventLog());
