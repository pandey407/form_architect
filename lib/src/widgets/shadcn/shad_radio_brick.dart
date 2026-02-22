import 'package:flutter/material.dart';
import 'package:form_architect/src/models/form_brick.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

class ShadRadioBrick extends StatefulWidget {
  const ShadRadioBrick({super.key, required this.brick});
  final FormBrick brick;

  @override
  State<ShadRadioBrick> createState() => _ShadRadioBrickState();
}

class _ShadRadioBrickState extends State<ShadRadioBrick> {
  dynamic groupValue;
  @override
  void initState() {
    super.initState();
    groupValue = widget.brick.value;
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.brick.options;
    if (options == null) return const SizedBox.shrink();
    return ShadFormBuilderField(
      id: widget.brick.key,
      initialValue: widget.brick.value,
      enabled: widget.brick.isEnabled,
      label: widget.brick.labelWidget,
      autovalidateMode: AutovalidateMode.disabled,
      validator: (value) => widget.brick.validate(value: value),
      builder: (FormFieldState field) {
        return ShadRadioGroup(
          axis: Axis.horizontal,
          spacing: 10,
          initialValue: widget.brick.value,
          onChanged: (dynamic value) {
            if (value == null) return;
            if (!widget.brick.isEnabled) return;
            field.didChange(value);
            setState(() {
              groupValue = value;
            });
          },
          items: options.map((option) {
            return ShadRadio(
              padding: EdgeInsetsGeometry.directional(start: 6),
              value: option.value,
              label: Text(option.label),
              circleSize: 8,
              size: 12,
            );
          }).toList(),
        );
      },
    );
  }
}
