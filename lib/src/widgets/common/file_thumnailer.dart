import 'dart:io';
import 'dart:typed_data';

import 'package:async/async.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:thumbnailer/thumbnailer.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class FileThumbnailer extends StatefulWidget {
  final XFile file;
  final bool isImage;
  final bool isVideo;
  final double thumbnailSize;

  /// Called when the user taps the remove button. When null, no remove button
  /// is shown (use this for read-only previews).
  final void Function(XFile)? onRemove;

  const FileThumbnailer({
    super.key,
    required this.file,
    required this.isImage,
    required this.isVideo,
    required this.thumbnailSize,
    this.onRemove,
  });

  @override
  State<FileThumbnailer> createState() => _FileThumbnailerState();
}

class _FileThumbnailerState extends State<FileThumbnailer> {
  final AsyncMemoizer<Uint8List?> _thumbnailMemoizer = AsyncMemoizer();

  Future<Uint8List?> _generateVideoThumbnail() {
    return _thumbnailMemoizer.runOnce(() async {
      try {
        final thumbnail = await VideoThumbnail.thumbnailData(
          video: widget.file.path,
          imageFormat: ImageFormat.PNG,
          maxHeight: (widget.thumbnailSize * 2).toInt(),
          quality: 75,
        );
        return thumbnail;
      } catch (e) {
        debugPrint('Error generating video thumbnail: $e');
        return null;
      }
    });
  }

  String _getMimeType(XFile file) {
    final mimeType = lookupMimeType(file.path);
    return mimeType ?? 'application/octet-stream';
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colorScheme = theme.colorScheme;

    Widget preview;

    if (widget.isImage) {
      preview = Image.file(
        File(widget.file.path),
        fit: BoxFit.cover,
        width: widget.thumbnailSize,
        height: widget.thumbnailSize,
      );
    } else if (widget.isVideo) {
      preview = FutureBuilder<Uint8List?>(
        future: _generateVideoThumbnail(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: colorScheme.secondary,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          } else if (snapshot.hasData && snapshot.data != null) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(snapshot.data!, fit: BoxFit.cover),
                Center(
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            );
          } else {
            return Container(
              color: colorScheme.secondary,
              child: Center(
                child: Icon(
                  Icons.play_circle_outline,
                  color: colorScheme.foreground,
                  size: 28,
                ),
              ),
            );
          }
        },
      );
    } else {
      // Use thumbnailer to get the appropriate icon for the file type
      final mimeType = _getMimeType(widget.file);
      final fileIcon = Thumbnailer.getIconDataForMimeType(mimeType);
      final ext = _getFileExtension(widget.file);

      preview = Container(
        color: colorScheme.accent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(fileIcon, color: colorScheme.accentForeground, size: 32),
            if (ext.isNotEmpty) ...[
              SizedBox(height: 4),
              Text(
                ext,
                style: theme.textTheme.small.copyWith(
                  color: colorScheme.accentForeground,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: widget.thumbnailSize,
          height: widget.thumbnailSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colorScheme.muted),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: preview,
          ),
        ),
        if (widget.onRemove != null)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: () => widget.onRemove!(widget.file),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: colorScheme.destructive,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: 12,
                  color: colorScheme.destructiveForeground,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _getFileExtension(XFile file) {
    final name = file.name;
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < name.length - 1) {
      return name.substring(dotIndex + 1).toUpperCase();
    }
    return '';
  }
}
