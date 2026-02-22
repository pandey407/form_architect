import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_architect/src/models/form_brick.dart';
import 'package:form_architect/src/utils/custom_dropdown_theme_ext.dart';
import 'package:form_architect/src/widgets/regular/brick_error.dart';

/// A form field widget for selecting a single value from a dropdown.
///
/// [SingleSelectDropdownBrick] renders a dropdown menu using the options provided by the [FormBrick].
/// The list of options is filtered via search. The selection is handled via [CustomDropdown]'s
/// searchRequest constructor, enabling filtering on search input.
///
/// The selected value is available via the associated [FormBrick.value]. Widget can be enabled or
/// disabled via [FormBrick.isEnabled]. The generic type [T] denotes the type of the selectable values.
///
/// Example:
/// ```dart
/// SingleSelectDropdownBrick<String>(
///   brick: FormBrick<String>(
///     key: 'favorite_pet',
///     label: 'Favorite Pet',
///     hint: 'Choose one',
///     type: FormBrickType.singleSelectdropdown,
///     value: 'dog',
///     options: [
///       FormBrickOption(value: 'dog', label: 'Dog'),
///       FormBrickOption(value: 'cat', label: 'Cat'),
///     ],
///   ),
/// )
/// ```
class SingleSelectDropdownBrick extends StatefulWidget {
  /// Creates a [SingleSelectDropdownBrick] for a [FormBrick].
  const SingleSelectDropdownBrick({super.key, required this.brick});

  /// The [FormBrick] providing value, options, and configuration.
  final FormBrick brick;

  @override
  State<SingleSelectDropdownBrick> createState() =>
      _SingleSelectDropdownBrickState();
}

/// State for [SingleSelectDropdownBrick]. Manages current selection and available options.
class _SingleSelectDropdownBrickState extends State<SingleSelectDropdownBrick> {
  /// Holds the initially selected value.
  late dynamic initialValue;

  /// List of available options.
  late List<FormBrickOption> options;

  @override
  void initState() {
    super.initState();
    initialValue = widget.brick.value;
    options = widget.brick.options ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return FormBuilderField(
      name: widget.brick.key,
      enabled: widget.brick.isEnabled,
      validator: (value) => widget.brick.validate(value: value),
      builder: (FormFieldState field) {
        final hasError = field.hasError && field.errorText != null;
        return BrickError(
          field: field,
          child: EmptyInputDecorator(
            child: CustomDropdown<FormBrickOption>.searchRequest(
              futureRequest: (query) async {
                return options
                    .where(
                      (e) =>
                          e.label.toLowerCase().contains(query.toLowerCase()),
                    )
                    .toList();
              },

              decoration: Theme.of(
                context,
              ).customDropdownDecoration(hasError: hasError),

              /// Hint text for dropdown search/display.
              hintText: widget.brick.hint,

              /// The item initially selected (if any).
              initialItem: options.firstWhereOrNull(
                (e) => e.value == initialValue,
              ),

              /// The list of all available options.
              items: options,

              /// Builds a widget for each item in the dropdown list.
              listItemBuilder: (context, item, isSelected, onItemSelect) {
                return Text(item.label);
              },

              /// Builds the dropdown's header; how the selected item appears in the field.
              headerBuilder: (context, selectedItem, enabled) {
                return Text(selectedItem.label);
              },

              /// Whether the dropdown is enabled for interaction.
              enabled: widget.brick.isEnabled,
              validateOnChange: true,
              closeDropDownOnClearFilterSearch: true,

              /// Handles value selection and updates form state.
              onChanged: (FormBrickOption? selectedOption) {
                if (selectedOption == null) return;
                final selectedValue = selectedOption.value;
                setState(() {
                  initialValue = selectedValue;
                  field.didChange(selectedValue);
                });
              },
            ),
          ),
        );
      },
    );
  }
}
