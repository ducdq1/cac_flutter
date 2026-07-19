import 'package:flutter/material.dart';

class FormTools {
  static void requestFocus(
      {required FocusNode currentFocusNode,
      FocusNode? nextFocusNode,
      required BuildContext context}) {
    currentFocusNode.unfocus();
    if (nextFocusNode != null) {
      FocusScope.of(context).requestFocus(nextFocusNode);
    }
  }
}
