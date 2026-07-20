/// Helpers for turning what a user pastes into a Google Drive folder ID.
///
/// Users commonly paste a full folder URL instead of the bare ID. We extract
/// the ID from the common URL shapes and otherwise fall back to treating the
/// input as a raw ID (after light validation).
class DriveFolderUrlParser {
  DriveFolderUrlParser._();

  /// Drive folder/file IDs are URL-safe base64-ish tokens. Accept a generous
  /// character set but a sensible minimum length to reject obvious noise.
  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_-]{10,}$');

  /// Matches `/folders/{id}` in a Drive URL path.
  static final RegExp _foldersInPath = RegExp(r'/folders/([A-Za-z0-9_-]+)');

  /// Extracts a folder ID from [input], which may be a raw ID or a Drive URL.
  ///
  /// Supported forms include:
  /// - `https://drive.google.com/drive/folders/{id}`
  /// - `https://drive.google.com/drive/u/0/folders/{id}`
  /// - `https://drive.google.com/drive/folders/{id}?usp=sharing`
  /// - `https://drive.google.com/open?id={id}`
  /// - a bare `{id}`
  ///
  /// Returns null when nothing that looks like an ID can be found.
  static String? extractFolderId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Bare ID (most common after the user follows the in-app hint).
    if (_idPattern.hasMatch(trimmed)) return trimmed;

    // Try to parse as a URL and pull the ID from the path or query.
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      final fromQuery = uri.queryParameters['id'];
      if (fromQuery != null && _idPattern.hasMatch(fromQuery)) {
        return fromQuery;
      }
      final pathMatch = _foldersInPath.firstMatch(uri.path);
      if (pathMatch != null) {
        final id = pathMatch.group(1);
        if (id != null && _idPattern.hasMatch(id)) return id;
      }
    }

    // Last resort: scan the raw text for a `/folders/{id}` fragment.
    final anyMatch = _foldersInPath.firstMatch(trimmed);
    if (anyMatch != null) {
      final id = anyMatch.group(1);
      if (id != null && _idPattern.hasMatch(id)) return id;
    }

    return null;
  }

  /// Whether [value] looks like a plausible bare Drive folder ID.
  static bool looksLikeId(String value) => _idPattern.hasMatch(value.trim());
}
