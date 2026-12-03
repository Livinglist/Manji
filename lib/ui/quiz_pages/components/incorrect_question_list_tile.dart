import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/models/question.dart';
import 'package:kanji_dictionary/ui/components/chip_collections.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class IncorrectQuestionListTile extends StatelessWidget {
  IncorrectQuestionListTile({super.key, required this.question})
    : fontSize = typeToFontSize(question.questionType);

  final Question question;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final Kanji kanji = question.targetedKanji;
    final String wrongKana = question.choices[question.selected!];
    final String rightKana = question.rightAnswer;
    final String tag =
        UniqueKey().toString() +
        kanji.kanji +
        question.questionType.index.toString();
    return ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => KanjiDetailPage(kanji: kanji, tag: tag),
          ),
        );
      },
      leading: SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: Hero(
            tag: tag,
            child: Material(
              color: Colors.transparent,
              child: StreamBuilder<FontSelection>(
                key: ObjectKey(kanji.kanji),
                stream: SettingsBloc.instance.fontSelection,
                builder: (_, AsyncSnapshot<FontSelection> snapshot) {
                  return Text(
                    kanji.kanji,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontFamily: snapshot.data! == FontSelection.handwriting
                          ? Fonts.kazei
                          : Fonts.ming,
                    ),
                  );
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
              if (kanji.jlpt != 0)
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
                        'N${kanji.jlpt}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(),
              GradeChip(
                grade: kanji.grade,
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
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
                          fontSize: 14,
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
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(),
          if (question.questionType == QuestionType.kanjiToKatakana)
            Row(
              children: <Widget>[
                const Icon(
                  FontAwesomeIcons.checkCircle,
                  color: Colors.greenAccent,
                ),
                const Spacer(),
                Text(
                  rightKana,
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: fontSize,
                  ),
                ),
              ],
            ),
          if (question.questionType == QuestionType.kanjiToMeaning ||
              question.questionType == QuestionType.kanjiToHiragana)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Icon(
                  FontAwesomeIcons.checkCircle,
                  color: Colors.greenAccent,
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    rightKana,
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontSize: fontSize,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          const Divider(),
          if (question.questionType == QuestionType.kanjiToKatakana)
            Row(
              children: <Widget>[
                const Icon(
                  FontAwesomeIcons.timesCircle,
                  color: Colors.redAccent,
                ),
                const Spacer(),
                Text(
                  wrongKana,
                  style: TextStyle(color: Colors.redAccent, fontSize: fontSize),
                ),
              ],
            ),
          if (question.questionType == QuestionType.kanjiToMeaning ||
              question.questionType == QuestionType.kanjiToHiragana)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Icon(
                  FontAwesomeIcons.timesCircle,
                  color: Colors.redAccent,
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    wrongKana,
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: fontSize,
                    ),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          const Divider(),
          Text(
            question.targetedKanji.meaning,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  static double typeToFontSize(QuestionType type) {
    switch (type) {
      case QuestionType.kanjiToKatakana:
        return 22;
      case QuestionType.kanjiToMeaning:
        return 16;
      case QuestionType.kanjiToHiragana:
      case QuestionType.meaningToKanji:
      case QuestionType.yomikataToKanji:
        return 16;
    }
  }
}
