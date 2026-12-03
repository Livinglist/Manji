import 'package:material_ui/material_ui.dart';

class WarningSnackBar extends SnackBar {
  WarningSnackBar({super.key, required this.message})
    : super(backgroundColor: Colors.red, content: Text(message));

  final String message;
}
