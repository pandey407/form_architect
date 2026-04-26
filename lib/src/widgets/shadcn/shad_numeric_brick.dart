import 'package:flutter/material.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/widgets/common/numeric_brick_mixin.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ShadNumericBrick extends StatefulWidget {
  final FormBrick brick;

  const ShadNumericBrick({super.key, required this.brick});

  @override
  State<ShadNumericBrick> createState() => _ShadNumericBrickState();
}

class _ShadNumericBrickState extends State<ShadNumericBrick>
    with NumericBrickMixin<ShadNumericBrick> {
  @override
  FormBrick get brick => widget.brick;

  @override
  Widget build(BuildContext context) {
    return ShadInputFormField(
      id: brick.key,
      controller: controller,
      focusNode: focusNode,
      enabled: brick.isEnabled,
      label: brick.labelWidget,
      placeholder: brick.hintWidget,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: TextInputAction.next,
      validator: (value) => brick.validate(value: value),
      valueTransformer: transformValue,
    );
  }
}
