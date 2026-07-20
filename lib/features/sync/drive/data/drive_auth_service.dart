import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart' as gapis;

import 'drive_exceptions.dart';

/// A minimal view of the connected Google account.
class DriveAccount {
  const DriveAccount({required this.email, this.displayName});

  final String email;
  final String? displayName;
}

/// Wraps `google_sign_in` 7.x authentication + authorization for Drive.
///
/// Responsibilities:
/// - One-time `initialize()` of the sign-in SDK.
/// - Interactive connect (authenticate + authorize the Drive scope).
/// - Silent session restore (`attemptLightweightAuthentication`).
/// - Producing an authorized `googleapis` `AuthClient` for Drive REST calls.
/// - Sign out / disconnect.
///
/// Token storage is handled entirely by the platform SDK — HomeVault never
/// persists OAuth tokens manually.
class DriveAuthService {
  DriveAuthService();

  /// The single Drive scope used by HomeVault.
  ///
  /// Full `drive` scope is required (not `drive.file`) because the family
  /// model lets different Google accounts share one folder: a non-publisher
  /// device must list and download backup files that a DIFFERENT account
  /// created. `drive.file` only exposes files created by the current app for
  /// the current account, which would break cross-account download.
  static const String driveScope = drive.DriveApi.driveScope;

  /// Basic identity scope. The user's email is required to label the connected
  /// account in the UI and to key the family/publisher model. In
  /// `google_sign_in` 7.x the email is already returned by `authenticate()`,
  /// but it is also requested explicitly so consent is unambiguous.
  static const String emailScope = 'email';

  /// Scopes requested at sign-in: identity (email) + full Drive access.
  static const List<String> scopes = <String>[emailScope, driveScope];

  /// Web OAuth client id used as the Android `serverClientId`.
  ///
  /// Centralized here as the single source of truth. It is injected at build
  /// time via `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` (see
  /// `docs/google_drive_setup.md`). This value is a public OAuth *client id*
  /// (not a client secret): it identifies the app to Google and is safe to
  /// embed in the binary — no password, token or key is stored here. There is
  /// no built-in default; each deployment must supply its own client id from
  /// its own Google Cloud project.
  ///
  /// `google_sign_in` 7.x REQUIRES this on Android to issue ID tokens; without
  /// it the SDK throws "serverClientId must be provided on Android".
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  bool _initialized = false;
  GoogleSignInAccount? _account;

  /// Safe, non-sensitive debug logging. Never logs tokens, ids or secrets.
  void _log(String message) {
    if (kDebugMode) debugPrint('[DriveAuth] $message');
  }

  DriveAccount? get currentAccount => _account == null
      ? null
      : DriveAccount(email: _account!.email, displayName: _account!.displayName);

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      await GoogleSignIn.instance.initialize(
        serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
      );
      _initialized = true;
      _log('initialized (serverClientId='
          '${_serverClientId.isEmpty ? 'MISSING' : 'configured'})');
    } catch (e) {
      _log('initialize failed: $e');
      throw DriveException(
        DriveErrorCode.missingOAuthConfig,
        'Google Sign-In could not be initialised. Check that the OAuth '
        'configuration is set up. ($e)',
      );
    }
  }

  /// Attempts to restore a previous session without showing UI.
  Future<DriveAccount?> restoreSession() async {
    await _ensureInitialized();
    try {
      final result =
          await GoogleSignIn.instance.attemptLightweightAuthentication();
      if (result != null) _account = result;
      _log('lightweight restore: '
          '${result != null ? 'restored ${result.email}' : 'no session'}');
      return currentAccount;
    } catch (e) {
      // Silent restore failures are non-fatal; user can connect interactively.
      _log('lightweight restore failed (non-fatal): $e');
      return null;
    }
  }

  /// Interactive connect: authenticate the user and authorize the Drive scope.
  Future<DriveAccount> connect() async {
    await _ensureInitialized();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw const DriveException(
        DriveErrorCode.signInFailed,
        'Google Sign-In is not supported on this platform.',
      );
    }
    final GoogleSignInAccount account;
    try {
      _log('sign-in: starting interactive authenticate');
      account = await GoogleSignIn.instance.authenticate(scopeHint: scopes);
    } on GoogleSignInException catch (e) {
      throw _mapSignInException(e);
    } catch (e) {
      _log('sign-in: failed with $e');
      throw DriveException(
          DriveErrorCode.signInFailed, 'Google Sign-In failed: $e');
    }

    // Identity is now established: treat the account as connected immediately.
    // The caller persists this and the UI flips to "Connected".
    _account = account;
    _log('sign-in: authenticated as ${account.email}');

    // Best-effort: authorize the Drive scope up front so the first sync needs
    // no extra prompt. This is intentionally NON-FATAL.
    //
    // `authorizeScopes` must run from a context where user interaction is
    // allowed (see google_sign_in docs). On Android the authorization step can
    // require a fresh user-interaction context that isn't available right after
    // `authenticate()`, in which case it raises a `GoogleSignInException`. That
    // must NOT leave the account stuck on "Not connected": the Drive token is
    // obtained lazily later by [authorizedClient], which is invoked from real
    // user actions (verify folder / sync) where the prompt is valid.
    try {
      final existing = await account.authorizationClient
          .authorizationForScopes([driveScope]);
      if (existing == null) {
        await account.authorizationClient.authorizeScopes([driveScope]);
      }
      _log('sign-in: Drive scope authorized');
    } on GoogleSignInException catch (e) {
      _log('sign-in: Drive authorization deferred (${e.code.name})');
    } catch (e) {
      _log('sign-in: Drive authorization deferred ($e)');
    }

    return DriveAccount(
        email: account.email, displayName: account.displayName);
  }

  /// Returns an authorized `googleapis` client for Drive REST calls.
  ///
  /// Tries a non-interactive authorization first, then falls back to an
  /// interactive consent prompt if needed.
  Future<gapis.AuthClient> authorizedClient() async {
    await _ensureInitialized();
    final account = _account;
    if (account == null) {
      throw const DriveException(
        DriveErrorCode.notConnected,
        'Not connected to Google Drive. Connect an account first.',
      );
    }
    try {
      final authz =
          await account.authorizationClient.authorizationForScopes([
                driveScope,
              ]) ??
              await account.authorizationClient.authorizeScopes([driveScope]);
      return authz.authClient(scopes: [driveScope]);
    } on GoogleSignInException catch (e) {
      throw _mapSignInException(e);
    } catch (e) {
      throw DriveException(
        DriveErrorCode.insufficientScope,
        'Could not obtain Drive authorization: $e',
      );
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Ignore sign-out errors; we still clear local state.
    }
    _account = null;
  }

  Future<void> disconnect() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {
      // Ignore disconnect errors; we still clear local state.
    }
    _account = null;
  }

  DriveException _mapSignInException(GoogleSignInException e) {
    _log('sign-in exception: code=${e.code.name} '
        'description=${e.description ?? '-'}');
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
      case GoogleSignInExceptionCode.interrupted:
        return const DriveException(
            DriveErrorCode.signInCanceled, 'Sign-in was cancelled.');
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return const DriveException(
          DriveErrorCode.missingOAuthConfig,
          'Google Sign-In is not configured correctly for this app. Check that '
          'an Android OAuth client with the correct package name and SHA-1 '
          'fingerprint exists in the same Google Cloud project as the web '
          'client id.',
        );
      case GoogleSignInExceptionCode.uiUnavailable:
        return const DriveException(
          DriveErrorCode.signInFailed,
          'Sign-in UI is not available right now. Try again.',
        );
      case GoogleSignInExceptionCode.userMismatch:
        return const DriveException(
          DriveErrorCode.signInFailed,
          'A different Google account was returned. Please try again.',
        );
      default:
        return DriveException(
          DriveErrorCode.signInFailed,
          'Google Sign-In failed: ${e.description ?? e.code.name}',
        );
    }
  }
}

final driveAuthServiceProvider =
    Provider<DriveAuthService>((ref) => DriveAuthService());
