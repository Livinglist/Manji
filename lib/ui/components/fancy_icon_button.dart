import 'dart:math';

import 'package:material_ui/material_ui.dart';

enum IconType { star, fav }

class FancyIconButton extends StatefulWidget {
  const FancyIconButton({
    super.key,
    required this.isFaved,
    required this.icon,
    required this.iconBorder,
    required this.color,
    this.onTapped,
  });

  final bool isFaved;
  final VoidCallback? onTapped;
  final IconData icon;
  final IconData iconBorder;
  final Color color;

  @override
  State<StatefulWidget> createState() => FancyIconButtonState();
}

class FancyIconButtonState extends State<FancyIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  Tween<double> tween = Tween<double>(begin: 0, end: 6 * pi);
  late Icon icon;
  late bool isFaved;
  late ColorTween colorTween;

  @override
  void initState() {
    isFaved = widget.isFaved;

    icon = isFaved ? Icon(widget.icon) : Icon(widget.iconBorder);
    colorTween = isFaved
        ? ColorTween(begin: widget.color, end: Colors.white)
        : ColorTween(begin: Colors.white, end: widget.color);

    animationController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 200),
        )..addListener(() {
          if (animationController.isAnimating) {
            setState(() {
              icon = isFaved ? Icon(widget.icon) : Icon(widget.iconBorder);
            });
          }
        });
    //animationController.forward();
    super.initState();
  }

  void changeStatus() {
    isFaved = !isFaved;
    if (animationController.status == AnimationStatus.completed) {
      animationController.reverse();
    } else {
      animationController.forward();
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (_, __) {
        return Transform.rotate(
          angle: tween.animate(animationController).value,
          child: IconButton(
            icon: icon,
            color: colorTween.animate(animationController).value,
            onPressed: () {
              changeStatus();
              widget.onTapped?.call();
            },
          ),
        );
      },
    );
  }
}
