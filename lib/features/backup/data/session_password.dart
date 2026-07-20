import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the backup password for the current app session **in memory only**.
///
/// This is deliberately never persisted to disk. Per the agreed design, true
/// unattended (background) encrypted backups that would require a stored key
/// are deferred to a later phase. Automatic backups only run while the app is
/// alive and the user has entered the password this session.
class SessionPassword extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String value) => state = value;
  void clear() => state = null;
}

final sessionPasswordProvider =
    NotifierProvider<SessionPassword, String?>(SessionPassword.new);
