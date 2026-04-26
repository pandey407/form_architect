import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/models/form_validation_rule.dart';
import 'package:form_architect/src/utils/text_formatter.dart';
import 'package:form_architect/src/utils/type_parser_helper.dart';

/// Mixin that provides shared input formatting and keyboard configuration for
/// integer and floating-point numeric brick widgets.
///
/// Consumers must implement [brick] to expose the [FormBrick] being rendered.
/// The mixin manages [controller] and [focusNode] lifecycle automatically.
///
/// Usage:
/// ```dart
/// class _MyNumericBrickState extends State<MyNumericBrick>
///     with NumericBrickMixin<MyNumericBrick> {
///   @override
///   FormBrick get brick => widget.brick;
/// }
/// ```
mixin NumericBrickMixin<T extends StatefulWidget> on State<T> {
  /// The [FormBrick] this mixin operates on. Must be provided by the consumer.
  FormBrick get brick;

  late TextEditingController controller;
  late FocusNode focusNode;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: brick.value?.toString() ?? '');
    focusNode = FocusNode();
  }

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  bool get isIntegerBrick => brick.type.isIntegerType;
  bool get isFloatBrick => brick.type.isFloatType;

  /// Reads the [FormValidationRuleType.precision] rule and returns its value
  /// as a non-negative int, or null if no rule is set.
  int? get floatingPointPrecision {
    final rule = brick.validation?.firstWhereOrNull(
      (r) => r.type == FormValidationRuleType.precision,
    );
    return TypeParserHelper.parseNum(rule?.value)?.toInt();
  }

  TextInputType get keyboardType {
    if (isIntegerBrick) {
      return const TextInputType.numberWithOptions(
        decimal: false,
        signed: true,
      );
    }
    return const TextInputType.numberWithOptions(decimal: true, signed: true);
  }

  List<TextInputFormatter> get inputFormatters {
    if (isFloatBrick) {
      return [
        FloatingPointInputFormatter(
          decimalPlaces:
              floatingPointPrecision ??
              FloatingPointInputFormatter.defaultDecimalPlaces,
        ),
      ];
    }
    return [IntegerTextInputFormatter()];
  }

  num? transformValue(String? value) => TypeParserHelper.parseNum(value);
}
