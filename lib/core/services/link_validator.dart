/// Validates URLs for safety and correctness.
/// Rejects invalid schemes and patterns commonly used for phishing/XSS.
class LinkValidator {
  LinkValidator._();

  static const Set<String> _unsafeSchemes = {
    'javascript',
    'data',
    'vbscript',
    'file',
    'blob',
  };

  static const Set<String> _allowedSchemes = {
    'http',
    'https',
  };

  /// Returns null if valid, or an error description if invalid/unsafe.
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.isAbsolute) {
      return 'Invalid URL format';
    }

    final scheme = uri.scheme.toLowerCase();
    if (_unsafeSchemes.contains(scheme)) {
      return 'Unsafe URL scheme';
    }
    if (!_allowedSchemes.contains(scheme)) {
      return 'Unsupported URL scheme. Use http or https.';
    }

    return null;
  }

  /// Returns true if the link is valid and safe.
  static bool isValid(String? value) => validate(value) == null;

  /// Normalizes the URL for storage (trimmed, with scheme if missing).
  static String? normalize(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    var s = value.trim();
    if (!s.startsWith(RegExp(r'https?://'))) {
      s = 'https://$s';
    }
    return isValid(s) ? s : null;
  }

  /// Tries the input as-is, then with https://, then with https://www. before
  /// rejecting. Returns the first valid URL if any, or null if invalid.
  static String? validateAndNormalize(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    final lower = trimmed.toLowerCase();

    final variants = <String>[
      trimmed,
      if (!lower.startsWith('http://') && !lower.startsWith('https://'))
        'https://$trimmed',
      if (!lower.startsWith('www.') && !lower.startsWith('http'))
        'https://www.$trimmed',
    ];

    for (final v in variants) {
      if (validate(v) == null) return v;
    }
    return null;
  }
}
