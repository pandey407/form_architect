import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:collection/collection.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/models/form_validation_rule.dart';
import 'package:form_architect/src/utils/type_parser_helper.dart';
import 'package:image_picker/image_picker.dart';

/// Mixin that provides media/file picking logic for image, video, and file
/// brick widgets.
///
/// Consumers must implement [brick] to expose the [FormBrick] being rendered.
///
/// Usage:
/// ```dart
/// class _MyFileBrickState extends State<MyFileBrick>
///     with FileBrickPickerMixin<MyFileBrick> {
///   @override
///   FormBrick get brick => widget.brick;
/// }
/// ```
mixin FileBrickPickerMixin<T extends StatefulWidget> on State<T> {
  /// The [FormBrick] this mixin operates on. Must be provided by the consumer.
  FormBrick get brick;

  final ImagePicker _picker = ImagePicker();

  bool get isImageBrick => brick.type == FormBrickType.image;
  bool get isVideoBrick => brick.type == FormBrickType.video;
  bool get isFileBrick => brick.type == FormBrickType.file;

  /// Returns the maximum number of files allowed from validation rules, or null if none.
  int? get maxFiles {
    final rule = brick.validation?.firstWhere(
      (r) => r.type == FormValidationRuleType.max,
      orElse: () => const FormValidationRule(
        type: FormValidationRuleType.max,
        message: '',
      ),
    );
    final value = rule?.value;
    if (value == null) return null;
    return TypeParserHelper.parseNum(value)?.toInt();
  }

  /// Returns the allowed file extensions from validation rules, or null if none.
  List<String>? get allowedFileExtensions {
    final rule = brick.validation?.firstWhere(
      (r) => r.type == FormValidationRuleType.allowedFileExtensions,
      orElse: () => const FormValidationRule(
        type: FormValidationRuleType.allowedFileExtensions,
        message: '',
      ),
    );
    final value = rule?.value;
    if (value == null) return null;
    return TypeParserHelper.parseAllowedExtensions(value);
  }

  /// Resolves which [ImageSource] to use when picking an image or video.
  ///
  /// - No rule / empty → defaults to [ImageSource.gallery].
  /// - Single source → uses it directly.
  /// - Both sources → shows a bottom sheet and lets the user choose.
  ///   Returns null if the sheet is dismissed without a selection.
  Future<ImageSource?> resolveImageSource() async {
    final sources = TypeParserHelper.parseMediaSources(
      brick.validation
          ?.firstWhereOrNull(
            (r) => r.type == FormValidationRuleType.mediaSource,
          )
          ?.value,
    );
    if (sources == null || sources.isEmpty) return ImageSource.gallery;
    if (sources.length == 1) {
      return sources.first == MediaSource.camera
          ? ImageSource.camera
          : ImageSource.gallery;
    }
    if (!mounted) return null;
    return showModalBottomSheet<ImageSource>(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Select Source',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SourceOption(
                        icon: Icons.camera_alt_outlined,
                        label: 'Camera',
                        onTap: () => Navigator.pop(ctx, ImageSource.camera),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SourceOption(
                        icon: Icons.photo_library_outlined,
                        label: 'Gallery',
                        onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Picks files according to the current brick type (image, video, or file).
  ///
  /// [remainingSlots] limits the number of files to select, if provided.
  /// Returns an empty list if nothing was picked or if [remainingSlots] <= 0.
  ///
  /// For images/videos:
  ///   - Camera or single remaining slot → single-item pick.
  ///   - Otherwise → multi-pick up to [remainingSlots].
  /// For files:
  ///   - Uses [FilePicker] respecting [allowedFileExtensions].
  Future<List<XFile>> pickFiles({int? remainingSlots}) async {
    try {
      if (remainingSlots != null && remainingSlots <= 0) return [];

      List<XFile> limitFiles(List<XFile> files) {
        if (remainingSlots == null) return files;
        return files.take(remainingSlots).toList();
      }

      if (isImageBrick) {
        final source = await resolveImageSource();
        if (source == null) return [];
        // Camera captures one shot at a time; also use single-pick when only 1 slot remains.
        if (source == ImageSource.camera || remainingSlots == 1) {
          final XFile? image = await _picker.pickImage(source: source);
          return image != null ? [image] : [];
        }
        final images = await _picker.pickMultiImage(limit: remainingSlots);
        return limitFiles(images);
      }

      if (isVideoBrick) {
        final source = await resolveImageSource();
        if (source == null) return [];
        // Camera captures one clip at a time; also use single-pick when only 1 slot remains.
        if (source == ImageSource.camera || remainingSlots == 1) {
          final XFile? video = await _picker.pickVideo(source: source);
          return video != null ? [video] : [];
        }
        final videos = await _picker.pickMultiVideo(limit: remainingSlots);
        return limitFiles(videos);
      }

      if (isFileBrick) {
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
        if (result != null) return limitFiles(result.xFiles);
      }

      return [];
    } catch (e) {
      debugPrint('Error picking files: $e');
      return [];
    }
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(height: 10),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
