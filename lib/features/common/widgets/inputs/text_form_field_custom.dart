import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'c_input_decoration.dart';

export 'c_input_decoration.dart';

/// Thin, null-safe wrapper around Flutter's [TextFormField] that keeps the
/// call-site API the app already uses (notably a [CInputDecoration] that
/// supports the custom `isMandate` required-asterisk).
class TextFormFieldCustom extends StatelessWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final CInputDecoration decoration;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextStyle? style;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final bool autofocus;
  final bool readOnly;
  final bool obscureText;
  final String obscuringCharacter;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final Color? cursorColor;
  final double? cursorWidth;
  final EdgeInsets scrollPadding;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onEditingComplete;
  final GestureTapCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;

  const TextFormFieldCustom({
    Key? key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.decoration = const CInputDecoration(),
    this.keyboardType,
    this.textInputAction,
    this.style,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.autofocus = false,
    this.readOnly = false,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.cursorColor,
    this.cursorWidth = 2.0,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.inputFormatters,
    this.onEditingComplete,
    this.onTap,
    this.onFieldSubmitted,
    this.onChanged,
    this.validator,
    this.autovalidateMode,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      focusNode: focusNode,
      decoration: decoration.toInputDecoration(),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: style,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      autofocus: autofocus,
      readOnly: readOnly,
      obscureText: obscureText,
      obscuringCharacter: obscuringCharacter,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      maxLength: maxLength,
      cursorColor: cursorColor,
      cursorWidth: cursorWidth ?? 2.0,
      scrollPadding: scrollPadding,
      inputFormatters: inputFormatters,
      onEditingComplete: onEditingComplete,
      onTap: onTap,
      onFieldSubmitted: onFieldSubmitted,
      onChanged: onChanged,
      validator: validator,
      autovalidateMode: autovalidateMode,
      enabled: enabled,
    );
  }
}
