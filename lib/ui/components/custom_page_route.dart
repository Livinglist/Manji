import 'package:material_ui/material_ui.dart';

class ScaleRoute extends PageRouteBuilder<void> {
  ScaleRoute({required this.widget})
    : super(
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return widget;
            },
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              return ScaleTransition(
                scale: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0, 0.50),
                  ),
                ),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 1.5, end: 1).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: const Interval(0.50, 1),
                    ),
                  ),
                  child: child,
                ),
              );
            },
      );
  final Widget widget;
}
