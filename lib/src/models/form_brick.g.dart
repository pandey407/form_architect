// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'form_brick.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FormBrick _$FormBrickFromJson(Map<String, dynamic> json) => FormBrick(
  key: json['question_key'] as String,
  type: $enumDecode(_$FormBrickTypeEnumMap, json['type']),
  label: json['label'] as String?,
  hint: json['hint'] as String?,
  value: json['value'],
  values: json['values'] as List<dynamic>?,
  options: (json['options'] as List<dynamic>?)
      ?.map((e) => FormBrickOption.fromJson(e as Map<String, dynamic>))
      .toList(),
  validation: (json['validation'] as List<dynamic>?)
      ?.map((e) => FormValidationRule.fromJson(e as Map<String, dynamic>))
      .toList(),
  isEnabled: json['isEnabled'] as bool? ?? true,
  flex: (json['flex'] as num?)?.toInt(),
);

Map<String, dynamic> _$FormBrickToJson(FormBrick instance) => <String, dynamic>{
  'flex': ?instance.flex,
  'question_key': instance.key,
  'type': _$FormBrickTypeEnumMap[instance.type]!,
  'label': ?instance.label,
  'hint': ?instance.hint,
  'value': ?instance.value,
  'values': ?instance.values,
  'options': ?instance.options,
  'validation': ?instance.validation,
  'isEnabled': instance.isEnabled,
};

const _$FormBrickTypeEnumMap = {
  FormBrickType.text: 'TEXT',
  FormBrickType.textArea: 'TEXTAREA',
  FormBrickType.password: 'PASSWORD',
  FormBrickType.float: 'FLOAT',
  FormBrickType.integer: 'INTEGER',
  FormBrickType.radio: 'RADIO',
  FormBrickType.toggle: 'TOGGLE',
  FormBrickType.singleSelectdropdown: 'SINGLE_SELECT_DROPDOWN',
  FormBrickType.multiSelectDropdown: 'MULTI_SELECT_DROPDOWN',
  FormBrickType.date: 'DATE',
  FormBrickType.time: 'TIME',
  FormBrickType.dateTime: 'DATE_TIME',
  FormBrickType.image: 'IMAGE',
  FormBrickType.video: 'VIDEO',
  FormBrickType.file: 'FILE',
};

FormBrickOption _$FormBrickOptionFromJson(Map<String, dynamic> json) =>
    FormBrickOption(
      value: json['value'],
      label: json['label'] as String,
      disabled: json['disabled'] as bool? ?? false,
    );

Map<String, dynamic> _$FormBrickOptionToJson(FormBrickOption instance) =>
    <String, dynamic>{
      'value': ?instance.value,
      'label': instance.label,
      'disabled': instance.disabled,
    };
