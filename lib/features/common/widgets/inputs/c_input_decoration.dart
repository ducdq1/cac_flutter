import 'package:flutter/material.dart';

/// Lightweight, null-safe replacement for the previously-vendored
/// `CInputDecoration`. It mirrors the subset of [InputDecoration] the app uses
/// and adds the custom [isMandate] flag, which renders a red "*" after the
/// label to mark a required field.
class CInputDecoration {
  final String? labelText;
  final TextStyle? labelStyle;
  final String? helperText;
  final TextStyle? helperStyle;
  final String? hintText;
  final TextStyle? hintStyle;
  final String? errorText;
  final TextStyle? errorStyle;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? counter;
  final String? counterText;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final InputBorder? focusedErrorBorder;
  final bool? filled;
  final Color? fillColor;
  final bool isMandate;

  const CInputDecoration({
    this.labelText,
    this.labelStyle,
    this.helperText,
    this.helperStyle,
    this.hintText,
    this.hintStyle,
    this.errorText,
    this.errorStyle,
    this.prefixIcon,
    this.suffixIcon,
    this.counter,
    this.counterText,
    this.contentPadding,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.filled,
    this.fillColor,
    this.isMandate = false,
  });

  /// Builds the equivalent Flutter [InputDecoration]. When [isMandate] is true
  /// and a [labelText] is present, a red asterisk is appended to the label.
  InputDecoration toInputDecoration() {
    Widget? label;
    if (isMandate && labelText != null) {
      label = Text.rich(
        TextSpan(
          text: labelText,
          style: labelStyle,
          children: const [
            TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red),
            ),
          ],
        ),
      );
    }
    return InputDecoration(
      label: label,
      labelText: label == null ? labelText : null,
      labelStyle: labelStyle,
      helperText: helperText,
      helperStyle: helperStyle,
      hintText: hintText,
      hintStyle: hintStyle,
      errorText: errorText,
      errorStyle: errorStyle,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      counter: counter,
      counterText: counterText,
      contentPadding: contentPadding,
      border: border,
      enabledBorder: enabledBorder,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedErrorBorder,
      filled: filled,
      fillColor: fillColor,
    );
  }
}
