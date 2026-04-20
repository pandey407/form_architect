import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/models/form_validation_rule.dart';
import 'package:form_architect/src/utils/type_parser_helper.dart';
import 'package:form_architect/src/widgets/common/file_thumnailer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ShadFileBrick extends StatefulWidget {
  const ShadFileBrick({super.key, required this.brick, this.readOnly = false});

  final FormBrick brick;
  final bool readOnly;

  @override
  State<ShadFileBrick> createState() => _ShadFileBrickState();
}

class _ShadFileBrickState extends State<ShadFileBrick> {
  final ImagePicker _picker = ImagePicker();

  bool get _isImage => widget.brick.type == FormBrickType.image;
  bool get _isVideo => widget.brick.type == FormBrickType.video;
  bool get _isFile => widget.brick.type == FormBrickType.file;

  /// Returns the maximum number of files allowed by this brick from validation rules, or null if none.
  int? get _maxFiles {
    final maxFilesRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.max,
    );
    final maxValue = maxFilesRule?.value;
    if (maxValue == null) return null;
    final max = TypeParserHelper.parseNum(maxValue)?.toInt();
    return max;
  }

  /// Returns the allowed file extensions for this brick from validation rules, or null if none.
  List<String>? get allowedFileExtensions {
    final extRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.allowedFileExtensions,
    );
    final allowedValue = extRule?.value;
    if (allowedValue == null) return null;
    final allowed = TypeParserHelper.parseAllowedExtensions(allowedValue);
    return allowed;
  }

  static const double _thumbnailSize = 72.0;

  /// Picks files according to the current brick type (image, video, or file).
  ///
  /// [remainingSlots] limits the number of files to select, if provided.
  /// Returns an empty list if nothing picked or if [remainingSlots] <= 0.
  ///
  /// For images/videos:
  ///   - If [remainingSlots] is 1, opens single picker.
  ///   - Otherwise, supports multiple selection (gallery/multi picker).
  /// For files:
  ///   - Uses [FilePicker] and returns up to [remainingSlots] files if set.
  Future<List<XFile>> _pick({int? remainingSlots}) async {
    try {
      if (remainingSlots != null && remainingSlots <= 0) {
        return [];
      }

      /// Helper to return up to [remainingSlots], or all if [remainingSlots] is null.
      List<XFile> limitFiles(List<XFile> files) {
        if (remainingSlots == null) return files;
        return files.take(remainingSlots).toList();
      }

      if (_isImage) {
        if (remainingSlots == 1) {
          final XFile? image = await _picker.pickImage(
            source: ImageSource.gallery,
          );
          return image != null ? [image] : [];
        }
        final images = await _picker.pickMultiImage(limit: remainingSlots);
        return limitFiles(images);
      }

      if (_isVideo) {
        if (remainingSlots == 1) {
          final XFile? video = await _picker.pickVideo(
            source: ImageSource.gallery,
          );
          return video != null ? [video] : [];
        }
        final videos = await _picker.pickMultiVideo(limit: remainingSlots);
        return limitFiles(videos);
      }

      if (_isFile) {
        FilePickerResult? result;
        try {
          if (allowedFileExtensions != null) {
            result = await FilePicker.platform.pickFiles(
              allowMultiple: true,
              type: FileType.custom,
              allowedExtensions: allowedFileExtensions,
            );
          } else {
            result = await FilePicker.platform.pickFiles(
              allowMultiple: true,
              type: FileType.any,
            );
          }
        } on PlatformException catch (e) {
          if (e.code == 'Unsupported file extension') {
            // Try again with FileType.any
            try {
              result = await FilePicker.platform.pickFiles(
                allowMultiple: true,
                type: FileType.any,
              );
            } catch (_) {
              result = null;
            }
          } else {
            rethrow;
          }
        }
        if (result != null) {
          return limitFiles(result.xFiles);
        }
      }

      return [];
    } catch (e) {
      debugPrint('Error picking files: $e');
      return [];
    }
  }

  IconData get _typeIcon {
    if (_isImage) return Icons.add_photo_alternate_outlined;
    if (_isVideo) return Icons.video_call_outlined;
    return Icons.upload_file_outlined;
  }

  /// Helper to reuse picking and apply the files to the field.
  Future<void> _handlePickAndApply(
    FormFieldState<List<XFile>> field,
    int? remainingSlots,
    List<XFile> selectedFiles,
  ) async {
    final addedFiles = await _pick(remainingSlots: remainingSlots);
    final updatedFiles = [...addedFiles, ...selectedFiles];
    field.didChange(updatedFiles);
  }

  List<String> _filePaths({List<XFile>? selectedFiles}) {
    final files = selectedFiles ?? <XFile>[];
    // Transform files to their paths for form submission
    return files
        .map((file) {
          return file.path;
        })
        .where((path) => path.isNotEmpty)
        .toList();
  }

  /// Renders a static, non-interactive file preview from string paths stored
  /// in [brick.values]. Used when [readOnly] is true.
  Widget _buildReadOnly(BuildContext context) {
    final theme = ShadTheme.of(context);
    final paths = (widget.brick.values ?? []).cast<String>();

    return ShadCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.brick.label != null) ...[
            Text(
              widget.brick.label!,
              style: theme.textTheme.small.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (paths.isEmpty)
            Row(
              children: [
                Icon(
                  _typeIcon,
                  size: 20,
                  color: theme.colorScheme.mutedForeground,
                ),
                const SizedBox(width: 8),
                Text('No files attached', style: theme.textTheme.muted),
              ],
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                height: _thumbnailSize + 8,
                child: Row(
                  children: paths
                      .map(
                        (path) => Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: FileThumbnailer(
                            file: XFile(path),
                            isImage: _isImage,
                            isVideo: _isVideo,
                            thumbnailSize: _thumbnailSize,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          if (paths.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${paths.length} ${paths.length == 1 ? 'file' : 'files'}',
              style: theme.textTheme.muted,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.readOnly) return _buildReadOnly(context);

    final theme = ShadTheme.of(context);

    return ShadFormBuilderField<List<XFile>>(
      enabled: widget.brick.isEnabled,
      label: widget.brick.labelWidget,
      decorationBuilder: (context) {
        return ShadDecoration(border: ShadBorder.all(width: 3));
      },
      id: widget.brick.key,
      validator: (selectedFiles) {
        return widget.brick.validate(
          values: _filePaths(selectedFiles: selectedFiles),
        );
      },
      builder: (field) {
        final selectedFiles = field.value ?? <XFile>[];

        final remainingSlots = _maxFiles != null
            ? _maxFiles! - selectedFiles.length
            : null;
        final canSelectMore = remainingSlots != 0 || remainingSlots == null;
        return ShadCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // File area
              if (selectedFiles.isEmpty)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _handlePickAndApply(field, remainingSlots, selectedFiles),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          _typeIcon,
                          size: 32,
                          color: theme.colorScheme.mutedForeground,
                        ),
                        SizedBox(height: 8),
                        if (widget.brick.hint != null)
                          Text(
                            widget.brick.hint!,
                            style: theme.textTheme.muted,
                          ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    if (canSelectMore) ...[
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _handlePickAndApply(
                          field,
                          remainingSlots,
                          selectedFiles,
                        ),
                        child: Container(
                          width: _thumbnailSize,
                          height: _thumbnailSize,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                          child: Icon(
                            Icons.add,
                            size: 24,
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                      ),
                      if (selectedFiles.isNotEmpty) SizedBox(width: 10),
                    ],
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          height: _thumbnailSize + 20,
                          child: Row(
                            children: selectedFiles
                                .map(
                                  (file) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0,
                                    ),
                                    child: FileThumbnailer(
                                      file: file,
                                      isImage: _isImage,
                                      isVideo: _isVideo,
                                      thumbnailSize: _thumbnailSize,
                                      onRemove: (file) {
                                        final updatedFiles = List<XFile>.from(
                                          selectedFiles,
                                        );
                                        updatedFiles.remove(file);
                                        field.didChange(updatedFiles);
                                      },
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              // File count indicator
              if (selectedFiles.isNotEmpty && _maxFiles != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${selectedFiles.length} of $_maxFiles files',
                    style: theme.textTheme.small,
                  ),
                ),
            ],
          ),
        );
      },
      valueTransformer: (values) {
        return _filePaths(selectedFiles: values);
      },
    );
  }
}
