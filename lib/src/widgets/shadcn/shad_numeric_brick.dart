import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/utils/utils.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ShadNumericBrick extends StatefulWidget {
  final FormBrick brick;

  const ShadNumericBrick({super.key, required this.brick});

  @override
  State<ShadNumericBrick> createState() => _ShadNumericBrickState();
}

class _ShadNumericBrickState extends State<ShadNumericBrick> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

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

  bool get _isInteger => widget.brick.type.isIntegerType;
  bool get _isFloat => widget.brick.type.isFloatType;

  TextInputType get _keyboardType {
    if (_isInteger) {
      return const TextInputType.numberWithOptions(
        decimal: false,
        signed: true,
      );
    }
    return const TextInputType.numberWithOptions(decimal: true, signed: true);
  }

  List<TextInputFormatter> get _inputFormatters {
    if (_isFloat) {
      return [FloatingPointInputFormatter()];
    }
    return [IntegerTextInputFormatter()];
  }

  @override
  Widget build(BuildContext context) {
    return ShadInputFormField(
      id: widget.brick.key,
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.brick.isEnabled,
      label: widget.brick.labelWidget,
      placeholder: widget.brick.hintWidget,
      keyboardType: _keyboardType,
      inputFormatters: _inputFormatters,
      textInputAction: TextInputAction.next,
      validator: (value) => widget.brick.validate(value: value),
      valueTransformer: (value) => TypeParserHelper.parseNum(value),
    );
  }
}
