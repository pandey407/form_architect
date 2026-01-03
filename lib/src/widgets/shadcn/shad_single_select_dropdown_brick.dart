import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:form_architect/src/models/form_brick.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

class ShadSingleSelectDropdownBrick<T> extends StatefulWidget {
  const ShadSingleSelectDropdownBrick({super.key, required this.brick});
  final FormBrick<T> brick;

  @override
  State<ShadSingleSelectDropdownBrick<T>> createState() =>
      _ShadSingleSelectDropdownBrickState<T>();
}

class _ShadSingleSelectDropdownBrickState<T>
    extends State<ShadSingleSelectDropdownBrick<T>> {
  late T? initialValue;
  late List<FormBrickOption<T>> options;
  late FormBrickOption? initialOption;
  @override
  void initState() {
    super.initState();
    initialValue = widget.brick.value;
    options = widget.brick.options ?? [];
    initialOption = options.firstWhereOrNull((e) => e.value == initialValue);
  }

  String searchValue = '';

  List<FormBrickOption> get filteredOptions => options
      .where((e) => e.label.toLowerCase().contains(searchValue.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return ShadSelectFormField<FormBrickOption>.withSearch(
      id: widget.brick.key,
      anchor: ShadAnchorAuto(offset: Offset(0, 10)),
      enabled: widget.brick.isEnabled,
      validator: (value) => widget.brick.validate(value: value?.value),
      options: [
        if (filteredOptions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text('No match found'),
          ),
        ...filteredOptions.map((option) {
          return Offstage(
            offstage: !filteredOptions.contains(option),
            child: ShadOption(value: option, child: Text(option.label)),
          );
        }),
      ],
      searchPlaceholder: Text("Search"),
      minWidth: double.infinity,
      onSearchChanged: (value) => setState(() => searchValue = value),
      label: widget.brick.labelWidget,
      placeholder: widget.brick.hintWidget,
      initialValue: initialOption,
      selectedOptionBuilder: (BuildContext context, value) {
        return Text(value.label);
      },
    );
  }
}
