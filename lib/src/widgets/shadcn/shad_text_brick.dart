import 'package:flutter/material.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/utils/utils.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

class ShadTextBrick extends StatefulWidget {
  final FormBrick brick;
  const ShadTextBrick({super.key, required this.brick});

  @override
  State<ShadTextBrick> createState() => _ShadTextBrickState();
}

class _ShadTextBrickState extends State<ShadTextBrick> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.brick.value?.toString() ?? '',
    );
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _isPassword => widget.brick.type.isPasswordType;

  @override
  Widget build(BuildContext context) {
    return ShadInputFormField(
      id: widget.brick.key,
      label: widget.brick.labelWidget,
      placeholder: widget.brick.hintWidget,
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.brick.isEnabled,
      obscureText: _isPassword && _obscurePassword,
      trailing: _isPassword
          ? ShadButton(
              width: 24,
              height: 24,
              padding: EdgeInsets.zero,
              child: Icon(
                _obscurePassword ? LucideIcons.eyeOff : LucideIcons.eye,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            )
          : null,
      validator: (value) => widget.brick.validate(value: value),
      valueTransformer: (value) {
        if (value == null || value.isEmpty) return null;
        if (value.isWhiteSpace) return null;
        return value;
      },
    );
  }
}
