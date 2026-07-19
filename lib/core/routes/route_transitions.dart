import 'package:flutter/material.dart';

/// Local replacement for the discontinued `route_transitions` package.
/// Provides [PageRouteTransition] and [AnimationType] with the same API
/// surface the app relied on.
enum AnimationType {
  fade,
  scale,
  shake,
  slide_right,
  slide_up,
}

class PageRouteTransition<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;
  final AnimationType animationType;

  PageRouteTransition({
    required this.builder,
    this.animationType = AnimationType.slide_right,
    Duration duration = const Duration(milliseconds: 300),
    RouteSettings? settings,
  }) : super(
          settings: settings,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
            final curved =
                CurvedAnimation(parent: animation, curve: Curves.easeInOut);
            switch (animationType) {
              case AnimationType.fade:
                return FadeTransition(opacity: curved, child: child);
              case AnimationType.scale:
                return ScaleTransition(scale: curved, child: child);
              case AnimationType.slide_up:
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                );
              case AnimationType.shake:
              case AnimationType.slide_right:
              default:
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                );
            }
          },
        );
}
