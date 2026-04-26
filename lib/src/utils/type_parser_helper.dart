import 'package:form_architect/src/models/form_validation_rule.dart';
import 'package:form_architect/src/utils/string_ext.dart';

/// Helper class for parsing and type conversion utilities, especially used for
/// parsing JSON or dynamic values into specific Dart types for form elements.
class TypeParserHelper {
  TypeParserHelper._();

  /// Attempts to parse a dynamic value as a num.
  /// Returns null if unable to parse.
  static num? parseNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }

  /// Attempts to parse a dynamic value as a DateTime.
  /// Returns null if unable to parse.
  static DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      if (value.isWhiteSpace) return null;
      // DateTime.tryParse handles many standard strings.
      return DateTime.tryParse(value);
    }
    return null;
  }

  /// Attempts to parse a value as a String.
  /// Returns null if value is null.
  static String? parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  /// Attempts to parse a dynamic value into a list of [MediaSource] values.
  ///
  /// Accepts:
  /// - A [List<MediaSource>] — returned as-is (fast path).
  /// - A [List] — each element is mapped: [MediaSource] passes through, [String] is parsed.
  /// - A comma-separated [String] — split and each part parsed.
  ///
  /// Unrecognised values are silently ignored.
  /// Returns null if input is null or no valid sources are found.
  static List<MediaSource>? parseMediaSources(dynamic value) {
    if (value == null) return null;
    if (value is List<MediaSource>) return value.isEmpty ? null : value;

    final Iterable<dynamic> items;
    if (value is List) {
      items = value;
    } else if (value is String) {
      if (value.isWhiteSpace) return null;
      items = value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    } else {
      return null;
    }

    final sources = items
        .map((e) {
          if (e is MediaSource) return e;
          if (e is String) return _mediaSourceFromString(e);
          return null;
        })
        .whereType<MediaSource>()
        .toList();
    return sources.isEmpty ? null : sources;
  }

  static MediaSource? _mediaSourceFromString(String value) {
    return switch (value.trim().toUpperCase()) {
      'CAMERA' => MediaSource.camera,
      'GALLERY' => MediaSource.gallery,
      _ => null,
    };
  }

  /// Attempts to parse a dynamic value as a list of allowed file extensions (lowercased, without leading dot).
  ///
  /// Accepts:
  /// - A [List<String>] — normalised directly (fast path).
  /// - A [List] — string elements are normalised, non-strings are ignored.
  /// - A comma-separated [String] — split and each part normalised.
  ///
  /// Returns null if input is null or no valid extensions are found.
  static List<String>? parseAllowedExtensions(dynamic value) {
    if (value == null) return null;

    final Iterable<dynamic> items;
    if (value is List) {
      items = value;
    } else if (value is String) {
      if (value.isWhiteSpace) return null;
      items = value.split(',');
    } else {
      return null;
    }

    final extensions = items
        .map((e) => e is String ? _normaliseExtension(e) : null)
        .whereType<String>()
        .where((e) => e.isNotEmpty)
        .toList();
    return extensions.isEmpty ? null : extensions;
  }

  static String _normaliseExtension(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'^\.'), '');
}
