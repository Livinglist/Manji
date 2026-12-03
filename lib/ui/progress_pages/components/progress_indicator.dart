import 'dart:math' show min;

import 'package:material_ui/material_ui.dart';

class ProgressIndicator extends StatefulWidget {
  const ProgressIndicator({super.key, this.value = 0.0, this.values})
    : assert(value >= 0.0 && value <= 1.0, 'Progress must be between 0 and 1.');

  final double value;
  final Map<int, double>? values;

  @override
  _ProgressIndicatorState createState() => _ProgressIndicatorState();
}

class _ProgressIndicatorState extends State<ProgressIndicator>
    with SingleTickerProviderStateMixin {
  final MaterialColor singleColor = Colors.grey;
  Map<int, double>? values;

  @override
  void initState() {
    values = widget.values;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (values != null) {
      final List<Widget> children = <Widget>[];

      for (final int studiedTimes
          in values!.keys.toList()..sort((int a, int b) => a.compareTo(b))) {
        final Color? color =
            Colors.blueGrey[min(800, 100 + 100 * studiedTimes)];
        children.add(
          LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(color!),
            value: widget.value * values![studiedTimes]!,
          ),
        );
      }

      return Container(
        width: MediaQuery.of(context).size.width,
        height: 4,
        color: Colors.white,
        child: Stack(children: children),
      );
    }

    return LinearProgressIndicator(
      valueColor: AlwaysStoppedAnimation<Color>(singleColor),
      value: widget.value,
    );
  }
}
