import 'package:flutter/material.dart';

import 'confirm_widget.dart';
import 'input_dialog_widget.dart';

Future showInputDialog({
  required BuildContext context,
  String? title,
  String? value,
  Icon? icon,
  Function? onSubmit,
  String? submitTitle,
  bool isWaitingLoading = false,
}) async {
  return await showDialog(
    context: context,
    builder: (_) => InputDialog(
      icon: icon,
      value: value,
      onSubmit: onSubmit,
      title: title,
      submitTitle: submitTitle,
      isWaitingLoadding: isWaitingLoading,
    ),
  );
}
