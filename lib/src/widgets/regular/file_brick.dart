import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/widgets/common/file_brick_picker_mixin.dart';
import 'package:form_architect/src/widgets/common/file_thumnailer.dart';
import 'package:image_picker/image_picker.dart';

class FileBrick extends StatefulWidget {
  const FileBrick({super.key, required this.brick, this.readOnly = false});

  final FormBrick brick;
  final bool readOnly;

  @override
  State<FileBrick> createState() => _FileBrickState();
}

class _FileBrickState extends State<FileBrick>
    with FileBrickPickerMixin<FileBrick> {
  @override
  FormBrick get brick => widget.brick;

  static const double _thumbnailSize = 72.0;

  IconData get _typeIcon {
    if (isImageBrick) return Icons.add_photo_alternate_outlined;
    if (isVideoBrick) return Icons.video_call_outlined;
    return Icons.upload_file_outlined;
  }

  /// Helper to reuse picking and apply the files to the field.
  Future<void> _handlePickAndApply(
    FormFieldState<List<XFile>> field,
    int? remainingSlots,
    List<XFile> selectedFiles,
  ) async {
    final addedFiles = await pickFiles(remainingSlots: remainingSlots);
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
    final theme = Theme.of(context);
    final paths = (widget.brick.values ?? []).cast<String>();

    return InputDecorator(
      decoration: InputDecoration(
        labelText: widget.brick.label,
        enabled: false,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (paths.isEmpty)
            Row(
              children: [
                Icon(
                  _typeIcon,
                  size: 20,
                  color: theme.disabledColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'No files attached',
                  style: theme.inputDecorationTheme.hintStyle,
                ),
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
                            isImage: isImageBrick,
                            isVideo: isVideoBrick,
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
              style: theme.inputDecorationTheme.helperStyle,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.readOnly) return _buildReadOnly(context);

    final theme = Theme.of(context);

    return FormBuilderField<List<XFile>>(
      name: widget.brick.key,
      enabled: widget.brick.isEnabled,
      validator: (selectedFiles) {
        return widget.brick.validate(
          values: _filePaths(selectedFiles: selectedFiles),
        );
      },
      builder: (field) {
        final selectedFiles = field.value ?? <XFile>[];

        final remainingSlots = maxFiles != null
            ? maxFiles! - selectedFiles.length
            : null;
        final canSelectMore = remainingSlots != 0 || remainingSlots == null;
        return InputDecorator(
          decoration: InputDecoration(
            labelText: widget.brick.label,
            hintText: widget.brick.hint,
            errorText: field.errorText,
            enabled: widget.brick.isEnabled,
          ),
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
                        Icon(_typeIcon, size: 32, color: theme.iconTheme.color),
                        SizedBox(height: 8),
                        if (widget.brick.hint != null)
                          Text(
                            widget.brick.hint!,
                            style: theme.inputDecorationTheme.hintStyle,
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
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Icon(
                            Icons.add,
                            size: 24,
                            color: (theme.iconTheme.color),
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
                                      isImage: isImageBrick,
                                      isVideo: isVideoBrick,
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
              if (selectedFiles.isNotEmpty && maxFiles != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${selectedFiles.length} of $maxFiles files',
                    style: theme.inputDecorationTheme.helperStyle,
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
