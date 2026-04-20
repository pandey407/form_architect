import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_architect/form_architect.dart';

import 'package:form_architect/src/models/form_element.dart';
import 'package:form_architect/src/widgets/regular/date_time_brick.dart';
import 'package:form_architect/src/widgets/regular/file_brick.dart';
import 'package:form_architect/src/widgets/regular/multi_select_dropdown_brick.dart';
import 'package:form_architect/src/widgets/regular/numeric_brick.dart';
import 'package:form_architect/src/widgets/regular/radio_brick.dart';
import 'package:form_architect/src/widgets/regular/single_select_dropdown_brick.dart';
import 'package:form_architect/src/widgets/regular/text_brick.dart';
import 'package:form_architect/src/widgets/regular/toggle_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_date_time_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_file_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_multi_select_dropdown_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_numeric_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_radio_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_single_select_dropdown_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_text_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_time_brick.dart';
import 'package:form_architect/src/widgets/shadcn/shad_toggle_brick.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Class to wrap validated form data and files separately.
class FormArchitectResult {
  /// Non-file fields (primitive data, text, etc)
  final Map<String, dynamic> fields;

  /// Files/images/videos, where value is the list of data/objects.
  final Map<String, List<String>?> files;

  const FormArchitectResult({required this.fields, required this.files});
}

/// Main builder widget that constructs a complete form from JSON configuration.
/// This widget handles parsing JSON, rendering the form layout, and managing form state.
///
/// To provide custom bricks, provide the [customBricks] mapping.
/// Example:
/// ```dart
/// FormArchitect(
///   form: myJson,
///   customBricks: {
///     FormBrickType.text: (ctx, brick) => CustomTextBrick(brick),
///     FormBrickType.date: (ctx, brick) => CustomDateBrick(brick: brick),
///   }
/// )
/// ```
class FormArchitect extends StatefulWidget {
  /// JSON string or Map containing the form configuration
  final dynamic form;

  /// Padding around the form
  final EdgeInsets? padding;

  /// Whether to use shadcn (ShadCN UI) bricks/widgets.
  final bool useShadcn;

  /// The initial values to fill in the fields of the form.
  final Map<String, dynamic>? initialValues;

  /// Initial file paths for file/image/video fields, keyed by field key.
  /// Used to populate file previews when [readOnly] is true.
  final Map<String, List<String>>? initialFiles;

  /// Whether the form should be rendered as read-only (no editing).
  final bool readOnly;

  const FormArchitect({
    super.key,
    required this.form,
    this.padding,
    required this.useShadcn,
    this.initialValues,
    this.initialFiles,
    this.readOnly = false,
  });

  @override
  State<FormArchitect> createState() => FormArchitectState();
}

class FormArchitectState extends State<FormArchitect> {
  late FormMasonry _formLayout;
  final _formBuilderState = GlobalKey<FormBuilderState>();
  final _shadFormState = GlobalKey<ShadFormState>();

  // Store initial values for later use
  Map<String, dynamic> get _initialValues => widget.initialValues ?? {};

  @override
  void initState() {
    super.initState();
    _loadFormFromJson();
  }

  /// Validates the form.
  /// If valid, returns a FormArchitectResult containing:
  ///   - fields: all non-file field values
  ///   - files: a map of all file/image/video fields and their values
  /// Returns `null` if validation fails.
  FormArchitectResult? validateBricks() {
    bool isValid;
    Map<String, dynamic> value;

    if (widget.useShadcn) {
      isValid = _shadFormState.currentState?.saveAndValidate() ?? false;
      if (!isValid) return null;
      value = _shadFormState.currentState?.value ?? {};
    } else {
      isValid = _formBuilderState.currentState?.saveAndValidate() ?? false;
      if (!isValid) return null;
      value = _formBuilderState.currentState?.value ?? {};
    }

    final bricks = _collectBricks(_formLayout);

    final filesMap = <String, List<String>?>{};
    final dataMap = <String, dynamic>{};

    for (final brick in bricks) {
      final k = brick.key;
      final v = value[k];
      if (brick.type.isFileType) {
        filesMap[k] = v as List<String>?;
      } else {
        dataMap[k] = v;
      }
    }
    return FormArchitectResult(fields: dataMap, files: filesMap);
  }

  void _loadFormFromJson() {
    try {
      if (widget.form is FormMasonry) {
        _formLayout = widget.form as FormMasonry;
      } else {
        Map<String, dynamic> jsonMap;

        if (widget.form is String) {
          jsonMap = json.decode(widget.form) as Map<String, dynamic>;
        } else if (widget.form is Map<String, dynamic>) {
          jsonMap = widget.form;
        } else {
          throw ArgumentError(
            'json must be either a String, Map<String, dynamic>, or FormMasonry',
          );
        }

        _formLayout = FormMasonry.fromJson(jsonMap);
      }
    } catch (e) {
      debugPrint('Error parsing form JSON: $e');
      rethrow;
    }
  }

  /// Collects all FormBrick elements (recursively) in the layout.
  List<FormBrick> _collectBricks(FormElement el) {
    if (el is FormBrick) {
      return [el];
    }
    if (el is FormMasonry) {
      return el.children.expand(_collectBricks).toList();
    }
    return [];
  }

  /// Helper to apply initialValues / initialFiles to bricks before rendering.
  ///
  /// File-type bricks are seeded from [initialFiles]; all other bricks from [initialValues].
  FormBrick _brickWithInitialValue(FormBrick brick) {
    final key = brick.key;

    if (brick.type.isFileType) {
      final paths = widget.initialFiles?[key];
      if (paths != null && paths.isNotEmpty) {
        return brick.copyWith(values: paths);
      }
      return brick;
    }

    if (_initialValues.containsKey(key)) {
      final dynamic v = _initialValues[key];
      if (brick.type.isMultiValueType) {
        return brick.copyWith(values: v is List ? v : [v]);
      } else {
        return brick.copyWith(value: v);
      }
    }
    return brick;
  }

  Widget _buildBrick(FormElement element) {
    if (element is FormMasonry) {
      return _buildMasonry(element);
    } else if (element is FormBrick) {
      return _buildFormBrick(_brickWithInitialValue(element));
    }
    return SizedBox.shrink();
  }

  Widget _buildMasonry(FormMasonry masonry) {
    final children = masonry.children.map((child) {
      final widget = _buildBrick(child);
      if (child.flex != null && masonry.type == FormMasonryType.row) {
        return Expanded(flex: child.flex!, child: widget);
      }
      return widget;
    }).toList();

    if (masonry.type == FormMasonryType.row) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _addSpacing(children, masonry.spacing, isRow: true),
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _addSpacing(children, masonry.spacing, isRow: false),
      );
    }
  }

  List<Widget> _addSpacing(
    List<Widget> children,
    double? spacing, {
    required bool isRow,
  }) {
    if (spacing == null || spacing == 0 || children.isEmpty) {
      return children;
    }

    final spacedChildren = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      spacedChildren.add(children[i]);
      if (i < children.length - 1) {
        spacedChildren.add(
          isRow ? SizedBox(width: spacing) : SizedBox(height: spacing),
        );
      }
    }
    return spacedChildren;
  }

  Widget _buildFormBrick(FormBrick brick) {
    // Determine which brick widget to use based on type and useShadcn flag
    if (widget.useShadcn) {
      switch (brick.type) {
        case FormBrickType.text:
        case FormBrickType.password:
        case FormBrickType.textArea:
          return ShadTextBrick(brick: brick);

        case FormBrickType.integer:
        case FormBrickType.float:
          return ShadNumericBrick(brick: brick);

        case FormBrickType.radio:
          return ShadRadioBrick(brick: brick);

        case FormBrickType.toggle:
          return ShadToggleBrick(brick: brick);

        case FormBrickType.singleSelectdropdown:
          return ShadSingleSelectDropdownBrick(brick: brick);

        case FormBrickType.multiSelectDropdown:
          return ShadMultiSelectDropdownBrick(brick: brick);

        case FormBrickType.date:
        case FormBrickType.dateTime:
          return ShadDateTimeBrick(brick: brick);
        case FormBrickType.time:
          return ShadTimeBrick(brick: brick);
        case FormBrickType.image:
        case FormBrickType.video:
        case FormBrickType.file:
          return ShadFileBrick(brick: brick, readOnly: widget.readOnly);
      }
    } else {
      switch (brick.type) {
        case FormBrickType.text:
        case FormBrickType.password:
        case FormBrickType.textArea:
          return TextBrick(brick: brick);

        case FormBrickType.integer:
        case FormBrickType.float:
          return NumericBrick(brick: brick);

        case FormBrickType.radio:
          return RadioBrick(brick: brick);

        case FormBrickType.toggle:
          return ToggleBrick(brick: brick);

        case FormBrickType.singleSelectdropdown:
          return SingleSelectDropdownBrick(brick: brick);

        case FormBrickType.multiSelectDropdown:
          return MultiSelectDropdownBrick(brick: brick);

        case FormBrickType.date:
        case FormBrickType.time:
        case FormBrickType.dateTime:
          return DateTimeBrick(brick: brick);

        case FormBrickType.image:
        case FormBrickType.video:
        case FormBrickType.file:
          return FileBrick(brick: brick, readOnly: widget.readOnly);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formContent = SingleChildScrollView(
      padding: widget.padding ?? EdgeInsets.all(16),
      child: _buildMasonry(_formLayout),
    );

    // Use AbsorbPointer to make the entire form read-only if requested
    final wrappedContent = widget.readOnly
        ? AbsorbPointer(child: formContent)
        : formContent;

    if (widget.useShadcn) {
      return ShadForm(key: _shadFormState, child: wrappedContent);
    } else {
      return FormBuilder(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        key: _formBuilderState,
        child: wrappedContent,
      );
    }
  }
}
