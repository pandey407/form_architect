import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/models/form_validation_rule.dart';
import 'package:form_architect/src/utils/utils.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ShadDateTimeBrick extends StatefulWidget {
  const ShadDateTimeBrick({super.key, required this.brick});
  final FormBrick brick;

  @override
  State<ShadDateTimeBrick> createState() => _ShadDateTimeBrickState();
}

class _ShadDateTimeBrickState extends State<ShadDateTimeBrick> {
  DateTime? get initialDateTime {
    final val = widget.brick.value;
    return TypeParserHelper.parseDateTime(val);
  }

  /// Returns the minimum [DateTime] that can be selected by this brick.
  ///
  /// If a `MIN` validation rule exists, its value is parsed as a [DateTime] and used.
  /// Otherwise, defaults to one year before the [initialDateTime] or [DateTime.now].
  DateTime get minDateTime {
    final usableInitialDateTime = initialDateTime ?? DateTime.now();
    final defaultMinDateTime = usableInitialDateTime.subtract(
      const Duration(days: 365),
    );
    final minDateRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.min,
    );

    final minDate = minDateRule != null
        ? TypeParserHelper.parseDateTime(minDateRule.value)
        : null;

    return minDate ?? defaultMinDateTime;
  }

  /// Returns the maximum [DateTime] that can be selected by this brick.
  ///
  /// If a `MAX` validation rule exists, its value is parsed as a [DateTime] and used.
  /// Otherwise, defaults to one year after the [initialDateTime].
  DateTime get maxDateTime {
    final usableInitialDateTime = initialDateTime ?? DateTime.now();
    final defaultMaxDateTime = usableInitialDateTime.add(
      const Duration(days: 365),
    );
    final maxDateRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.max,
    );

    final maxDate = maxDateRule != null
        ? TypeParserHelper.parseDateTime(maxDateRule.value)
        : null;

    return maxDate ?? defaultMaxDateTime;
  }

  /// Returns the pattern format string from validation rules if exists.
  ///
  /// This pattern is used to format the DateTime value when transforming it for form submission.
  /// For example: "yyyy-MM-ddTHH:mm:ss" or "yyyy-MM-dd"
  String get outputPattern {
    final patternRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.pattern,
    );

    if (patternRule?.value != null) {
      return patternRule!.value as String;
    }

    // Default patterns based on brick type
    switch (widget.brick.type) {
      case FormBrickType.date:
        return 'yyyy-MM-dd';
      case FormBrickType.time:
        return 'HH:mm:ss';
      case FormBrickType.dateTime:
        return 'yyyy-MM-ddTHH:mm:ss';
      default:
        return 'yyyy-MM-ddTHH:mm:ss';
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadDatePickerFormField(
      id: widget.brick.key,
      enabled: widget.brick.isEnabled,
      label: widget.brick.labelWidget,
      width: double.infinity,
      initialValue: initialDateTime,
      validator: (value) => widget.brick.validate(value: value),
      formatDate: (value) {
        return DateFormat(outputPattern).format(value);
      },
      valueTransformer: (value) {
        if (value == null) return null;
        try {
          return DateFormat(outputPattern).format(value.toUtc());
        } catch (e) {
          return null;
        }
      },
    );
  }
}
