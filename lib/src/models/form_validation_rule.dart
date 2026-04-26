import 'package:json_annotation/json_annotation.dart';
part 'form_validation_rule.g.dart';

/// Enum representing the type of validation rule that can be applied to a form field.
enum FormValidationRuleType {
  /// Field is required and cannot be empty.
  @JsonValue('REQUIRED')
  required,

  /// Value must be greater than or equal to a minimum value, or minimum length.
  ///
  /// For number fields: checks that number >= min.
  /// For date/time fields: checks that date/time >= min (inclusive).
  /// This rule can be either 'MIN' or 'MIN_LENGTH' for compatibility.
  @JsonValue('MIN')
  min,

  /// For string fields: checks that string length >= minLength.
  @JsonValue('MIN_LENGTH')
  minLength,

  /// Value must be less than or equal to a maximum value, or maximum length.
  ///
  /// For number fields: checks that number <= max.
  /// For date/time fields: checks that date/time <= max (inclusive).
  /// This rule can be either 'MAX' or 'MAX_LENGTH' for compatibility.
  @JsonValue('MAX')
  max,

  /// For string fields: checks that string length <= maxLength.
  @JsonValue('MAX_LENGTH')
  maxLength,

  /// For string fields: value must match a regular expression.
  /// For date fields: value represents the output format for the date.
  @JsonValue('PATTERN')
  pattern,

  /// For file fields: restricts allowed file extensions.
  ///
  /// Use this for file or upload-type fields to specify allowed file extensions (e.g. ['pdf', 'png']).
  @JsonValue('ALLOWED_FILE_EXTENSIONS')
  allowedFileExtensions,

  /// For float/decimal fields: restricts the number of digits allowed after the decimal point.
  ///
  /// The value should be a non-negative integer (e.g. `2` means up to 2 decimal places).
  @JsonValue('PRECISION')
  precision,

  /// For image/video fields: restricts the allowed media sources.
  ///
  /// The value should be a list of allowed sources from [MediaSource] (e.g. `[MediaSource.camera, MediaSource.gallery]`).
  @JsonValue('MEDIA_SOURCE')
  mediaSource,
}

/// Allowed media capture sources for image/video fields.
enum MediaSource {
  /// Capture media using the device camera.
  @JsonValue('CAMERA')
  camera,

  /// Pick media from the device gallery/photo library.
  @JsonValue('GALLERY')
  gallery,
}

/// Represents a validation rule applied to a form field.
///
/// Includes the type of rule and the associated value (if any),
/// such as the min/max for length, numeric, date/time validation, or a regex string for pattern matching.
@JsonSerializable(includeIfNull: false)
class FormValidationRule {
  /// The type of validation rule to apply (required, min, max, pattern, etc).
  final FormValidationRuleType type;

  /// The rule value.
  ///
  /// Type depends on the [type]:
  /// - For [FormValidationRuleType.min] or [FormValidationRuleType.max]:
  ///   - For number fields: a number (e.g. int, double) as the minimum or maximum value.
  ///   - For string fields: an int representing the min or max string length.
  ///   - For date/time fields: an ISO 8601 string (e.g. "2024-06-11T13:00:00Z") representing the min or max date/time value.
  /// - For [FormValidationRuleType.pattern]:
  ///   - For string fields: a regex string used for pattern matching.
  ///   - For date/time fields: a string representing output format.
  /// - For [FormValidationRuleType.allowedFileExtensions]: a list of allowed file extension strings (e.g. `['pdf', 'png']`).
  /// - For [FormValidationRuleType.precision]: a non-negative int representing the number of allowed decimal places (e.g. `2`).
  /// - For [FormValidationRuleType.mediaSource]: a list of [MediaSource] values as strings (e.g. `['CAMERA', 'GALLERY']`).
  /// - For others (like [FormValidationRuleType.required]), this can be null.
  ///
  final dynamic value;

  /// The error message to display if this validation rule fails.
  final String message;

  const FormValidationRule({
    required this.type,
    this.value,
    required this.message,
  });

  factory FormValidationRule.fromJson(Map<String, dynamic> json) =>
      _$FormValidationRuleFromJson(json);
  Map<String, dynamic> toJson() => _$FormValidationRuleToJson(this);
}
