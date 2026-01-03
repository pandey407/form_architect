import 'package:flutter/material.dart';
import 'package:form_architect/form_architect.dart';
import 'package:form_architect/src/utils/utils.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

class ShadToggleBrick extends StatefulWidget {
  final FormBrick brick;

  const ShadToggleBrick({super.key, required this.brick});

  @override
  State<ShadToggleBrick> createState() => _ShadToggleBrickState();
}

class _ShadToggleBrickState extends State<ShadToggleBrick> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadSwitchFormField(
      id: widget.brick.key,
      focusNode: _focusNode,
      enabled: widget.brick.isEnabled,
      inputLabel: widget.brick.labelWidget,
      inputSublabel: widget.brick.hintWidget,
      initialValue: widget.brick.value ?? false,
      validator: (value) => widget.brick.validate(value: value),
      valueTransformer: (value) => TypeParserHelper.parseNum(value),
    );
  }
}
