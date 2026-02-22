import 'package:flutter/material.dart';
import 'package:form_architect/form_architect.dart';

import 'package:shadcn_ui/shadcn_ui.dart';

class ShadMultiSelectDropdownBrick extends StatefulWidget {
  const ShadMultiSelectDropdownBrick({super.key, required this.brick});
  final FormBrick brick;

  @override
  State<ShadMultiSelectDropdownBrick> createState() =>
      _ShadMultiSelectDropdownBrickState();
}

class _ShadMultiSelectDropdownBrickState
    extends State<ShadMultiSelectDropdownBrick> {
  late Set<FormBrickOption>? initialSelectedOptions;

  late List initialValue;

  late List<FormBrickOption> options;

  @override
  void initState() {
    super.initState();
    options = widget.brick.options ?? [];
    initialValue = widget.brick.values ?? [];
    initialSelectedOptions = options
        .where((e) => initialValue.contains(e.value))
        .toSet();
  }

  String searchValue = '';

  List<FormBrickOption> get filteredOptions => options
      .where((e) => e.label.toLowerCase().contains(searchValue.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return ShadSelectMultipleFormField<FormBrickOption>.withSearch(
      id: widget.brick.key,
      anchor: ShadAnchorAuto(offset: Offset(0, 10)),
      enabled: widget.brick.isEnabled,
      allowDeselection: true,
      closeOnSelect: false,
      validator: (values) => widget.brick.validate(values: values?.toList()),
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
      minWidth: double.infinity,
      searchPlaceholder: Text("Search"),
      onSearchChanged: (value) => setState(() => searchValue = value),
      label: widget.brick.labelWidget,
      placeholder: widget.brick.hintWidget,
      initialValue: initialSelectedOptions,
      selectedOptionsBuilder: (BuildContext context, values) {
        return Text(values.map((v) => v.label).join(', '));
      },
      valueTransformer: (value) {
        return value?.map((e) => e.value).toList();
      },
    );
  }
}
