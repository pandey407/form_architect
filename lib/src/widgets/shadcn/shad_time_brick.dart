import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:form_architect/form_architect.dart';
import 'package:form_architect/src/utils/utils.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

class ShadTimeBrick extends StatefulWidget {
  const ShadTimeBrick({super.key, required this.brick});
  final FormBrick brick;

  @override
  State<ShadTimeBrick> createState() => _ShadTimeBrickState();
}

class _ShadTimeBrickState extends State<ShadTimeBrick> {
  ShadTimeOfDay? shadTimeOfDay(DateTime? dateTime) {
    if (dateTime == null) return null;
    return ShadTimeOfDay.fromDateTime(dateTime);
  }

  DateTime? get initialTime {
    final val = widget.brick.value;
    final DateTime? dateTime = TypeParserHelper.parseDateTime(val);

    return dateTime;
  }

  /// Returns the minimum [DateTime] that can be selected by this brick (if any).
  DateTime? get minTime {
    final minTimeRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.min,
    );

    if (minTimeRule != null) {
      final parsed = TypeParserHelper.parseDateTime(minTimeRule.value);
      return parsed;
    }
    return null;
  }

  /// Returns the maximum [DateTime] that can be selected by this brick (if any).
  DateTime? get maxTime {
    final maxTimeRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.max,
    );

    if (maxTimeRule != null) {
      final parsed = TypeParserHelper.parseDateTime(maxTimeRule.value);
      if (parsed != null) {
        return parsed;
      }
    }
    return null;
  }

  String get outputPattern {
    final patternRule = widget.brick.validation?.firstWhereOrNull(
      (rule) => rule.type == FormValidationRuleType.pattern,
    );
    if (patternRule?.value != null) {
      return patternRule!.value as String;
    }
    // Default to time pattern
    return 'HH:mm:ss';
  }

  @override
  Widget build(BuildContext context) {
    return ShadTimePickerFormField(
      id: widget.brick.key,
      label: widget.brick.labelWidget,
      enabled: widget.brick.isEnabled,
      initialValue: shadTimeOfDay(initialTime),
      validator: (value) => widget.brick.validate(
        value: value != null
            ? DateTime(1970, 1, 1, value.hour, value.minute)
            : null,
      ),
      valueTransformer: (value) {
        if (value == null) return null;
        try {
          final dt = DateTime(1970, 1, 1, value.hour, value.minute);
          return DateFormat(outputPattern).format(dt.toUtc());
        } catch (e) {
          return null;
        }
      },
    );
  }
}
