/// Class to wrap validated form data and files separately.
class FormArchitectResult {
  /// Non-file fields (primitive data, text, etc)
  final Map<String, dynamic> fields;

  /// Files/images/videos, where value is the list of data/objects.
  final Map<String, List<String>?> files;

  const FormArchitectResult({required this.fields, required this.files});
}
