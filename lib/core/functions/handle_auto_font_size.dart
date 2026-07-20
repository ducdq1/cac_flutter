import 'dart:math';
import 'dart:ui';

double handleAutoFontSize(double fontSize) {
  final view = PlatformDispatcher.instance.implicitView!;
  double result = fontSize *
      sqrt(view.physicalSize.width * view.physicalSize.width +
          view.physicalSize.height * view.physicalSize.height) *
      0.001;

  return result;
}
