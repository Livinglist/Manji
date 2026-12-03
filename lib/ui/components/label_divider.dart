import 'package:material_ui/material_ui.dart';

class LabelDivider extends StatelessWidget {
  const LabelDivider({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Flex(
        direction: Axis.horizontal,
        children: <Widget>[
          const Flexible(flex: 4, child: Divider(color: Colors.white60)),
          Flexible(flex: 3, child: Center(child: child)),
          const Flexible(flex: 4, child: Divider(color: Colors.white60)),
        ],
      ),
    );
  }
}
