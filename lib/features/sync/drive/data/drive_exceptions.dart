/// Categorised, user-friendly Drive error codes.
///
/// Every Drive operation maps low-level failures (network, auth, Drive API)
/// onto one of these so the UI can show a friendly message and never crash.
enum DriveErrorCode {
  signInCanceled,
  signInFailed,
  missingOAuthConfig,
  notConnected,
  noInternet,
  driveApiUnavailable,
  folderNotConfigured,
  folderInvalid,
  folderAccessDenied,
  folderNotFound,
  insufficientScope,
  uploadFailed,
  downloadFailed,
  manifestMissing,
  manifestInvalid,
  remoteFileMissing,
  deleteFailed,
  quotaExceeded,
  notPublisher,
  remoteNewerConflict,
  operationInProgress,
  checksumMismatch,
  timeout,
  unknown,
}

/// A handled Drive failure with a message safe to show to the user.
class DriveException implements Exception {
  const DriveException(this.code, this.message);

  final DriveErrorCode code;
  final String message;

  @override
  String toString() => message;
}
