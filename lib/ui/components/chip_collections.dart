import 'package:material_ui/material_ui.dart';

class GradeChip extends StatelessWidget {
  GradeChip({
    super.key,
    required this.grade,
    this.color = Colors.white,
    this.textStyle = const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  }) : label = getStr(grade);

  final int grade;
  final Color color;
  final String label;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          //boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)],
          color: color,
          borderRadius: const BorderRadius.all(
            Radius.circular(5), //                 <--- border radius here
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(label, style: textStyle),
        ),
      ),
    );
  }

  static String getStr(int grade) {
    if (grade > 3) {
      return '${grade}th Grade';
    } else {
      switch (grade) {
        case 1:
          return '1st Grade';
        case 2:
          return '2nd Grade';
        case 3:
          return '3rd Grade';
        case 0:
          return 'Junior High';
        default:
          throw Exception('Unmatched grade');
      }
    }
  }
}

class StrokeChip extends StatelessWidget {
  const StrokeChip({
    super.key,
    required this.stokeCount,
    this.color = Colors.white,
  }) : isCompact = false,
       label = "${"$stokeCount stroke"}${stokeCount == 1 ? "" : "s"}";

  const StrokeChip.compact({
    super.key,
    required this.stokeCount,
    this.color = Colors.white,
  }) : isCompact = true,
       label = "${"$stokeCount stroke"}${stokeCount == 1 ? "" : "s"}";

  final Color color;
  final int stokeCount;
  final String label;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          //boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)],
          color: color,
          borderRadius: const BorderRadius.all(
            Radius.circular(5), //                 <--- border radius here
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isCompact ? 12 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class JLPTChip extends StatelessWidget {
  const JLPTChip({super.key, required this.jlpt, this.color = Colors.white})
    : isCompact = false,
      label = 'N$jlpt';

  const JLPTChip.compact({
    super.key,
    required this.jlpt,
    this.color = Colors.white,
  }) : isCompact = true,
       label = 'N$jlpt';

  final Color color;
  final int jlpt;
  final String label;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    if (jlpt == 0) return Container();
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          //boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)],
          color: color,
          borderRadius: const BorderRadius.all(
            Radius.circular(5), //                 <--- border radius here
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isCompact ? 12 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
