import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/ui/components/chip_collections.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class CompactKanjiListTile extends StatelessWidget {
  const CompactKanjiListTile({
    super.key,
    required this.kanji,
    this.onLongPressed,
    this.onTap,
  });

  final Kanji kanji;
  final ValueChanged<String>? onLongPressed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        if (onTap != null) {
          onTap?.call();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => KanjiDetailPage(kanji: kanji),
            ),
          );
        }
      },
      onLongPress: () {
        if (onLongPressed != null) {
          onLongPressed?.call(kanji.kanji);
        }
      },
      leading: SizedBox(
        width: 28,
        height: 28,
        child: Center(
          child: Hero(
            tag: kanji.kanji,
            child: Material(
              color: Colors.transparent,
              child: StreamBuilder<FontSelection>(
                key: ObjectKey(kanji.kanji),
                stream: SettingsBloc.instance.fontSelection,
                initialData: SettingsBloc.instance.tempFontSelection,
                builder: (_, AsyncSnapshot<FontSelection> snapshot) {
                  if (snapshot.hasData) {
                    return Text(
                      kanji.kanji,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontFamily: snapshot.data! == FontSelection.handwriting
                            ? Fonts.kazei
                            : Fonts.ming,
                      ),
                    );
                  }
                  return Container();
                },
              ),
            ),
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 8),
          Wrap(
            children: <Widget>[
              JLPTChip.compact(jlpt: kanji.jlpt),
              GradeChip(
                grade: kanji.grade,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              StrokeChip.compact(stokeCount: kanji.strokes),
            ],
          ),
          const Divider(height: 0),
          Wrap(
            children: <Widget>[
              for (final String kunyomi in kanji.kunyomi)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(
                        Radius.circular(
                          5,
                        ), //                 <--- border radius here
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        kunyomi,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              for (final String onyomi in kanji.onyomi)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(
                        Radius.circular(
                          5,
                        ), //                 <--- border radius here
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        onyomi,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      subtitle: Text(kanji.meaning, style: const TextStyle(color: Colors.grey)),
    );
  }
}
