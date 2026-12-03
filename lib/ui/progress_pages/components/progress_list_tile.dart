import 'package:kanji_dictionary/ui/progress_pages/components/progress_indicator.dart';
import 'package:material_ui/material_ui.dart' hide ProgressIndicator;

class ProgressListTile extends StatelessWidget {
  const ProgressListTile({
    super.key,
    required this.title,
    required this.progress,
    this.onTap,
    this.studiedTimes,
    this.totalStudiedPercentage,
  });

  final String title;
  final double progress;
  final VoidCallback? onTap;
  final Map<int, double>? studiedTimes;
  final double? totalStudiedPercentage;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading: Padding(
        padding: EdgeInsets.zero,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Text(
              '${(totalStudiedPercentage ?? (progress * 100)).truncate()}%',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
      subtitle: ProgressIndicator(value: progress, values: studiedTimes),
      onTap: onTap,
    );
  }
}
