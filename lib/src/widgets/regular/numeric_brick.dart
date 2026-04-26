import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/widgets/common/numeric_brick_mixin.dart';

/// [NumericBrick] is a form field widget for integer and floating-point number inputs.
///
/// It supports:
/// - [FormBrickType.integer]: Integer input with numeric keyboard
/// - [FormBrickType.float]: Floating-point number input with numeric keyboard
///
/// The widget emits `num` values (int or double) instead of strings.
///
/// Example usage:
/// ```dart
/// NumericBrick(
///   brick: FormBrick(
///     key: 'age',
///     label: 'Age',
///     type: FormBrickType.integer,
///     value: 25,
///   ),
/// )
/// ```
class NumericBrick extends StatefulWidget {
  /// The [FormBrick] definition for this number field.
  final FormBrick brick;

  /// Creates a [NumericBrick] for the provided [FormBrick].
  const NumericBrick({super.key, required this.brick});

  @override
  State<NumericBrick> createState() => _NumericBrickState();
}

class _NumericBrickState extends State<NumericBrick>
    with NumericBrickMixin<NumericBrick> {
  @override
  FormBrick get brick => widget.brick;

  @override
  Widget build(BuildContext context) {
    return FormBuilderTextField(
      name: brick.key,
      controller: controller,
      focusNode: focusNode,
      enabled: brick.isEnabled,
      decoration: InputDecoration(labelText: brick.label, hintText: brick.hint),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: TextInputAction.next,
      validator: (value) => brick.validate(value: value),
      valueTransformer: transformValue,
    );
  }
}
