import 'dart:collection';
import 'dart:math';

import 'package:kanji_dictionary/models/sentence.dart';
import 'package:kanji_dictionary/utils/string_extension.dart';
import 'package:material_ui/material_ui.dart';

export 'package:kanji_dictionary/models/sentence.dart';

List<String> getKanjis(String text) {
  final List<String> kanjis = <String>[];
  for (int i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) > 12543) {
      kanjis.add(text[i]);
    }
  }
  return kanjis;
}

class FuriganaText extends StatelessWidget {
  const FuriganaText({
    super.key,
    required this.text,
    required this.tokens,
    this.markTarget = false,
    this.target,
    this.style,
    this.alignment = WrapAlignment.start,
    this.textAlign = TextAlign.start,
  });

  final bool markTarget;
  final String? target;
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final WrapAlignment alignment;
  final List<Token> tokens;

  @override
  Widget build(BuildContext context) {
    final List<RichText> richTexts = <RichText>[];

    final Queue<Token> queue = Queue<Token>.from(
      tokens.where(
        (Token element) =>
            text.contains(element.text) || element.furigana != null,
      ),
    );

    final Color unmarkedColor = Colors.white.withValues(alpha: 0.8);
    const Color markedColor = Colors.white;
    const MaterialColor targetColor = Colors.orange;
    final TextStyle furiganaTextStyle = style == null
        ? TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 0.5,
            color: markedColor,
          )
        : TextStyle(
            fontSize: (style!.fontSize ?? 14) * 0.5,
            color: style!.color,
          );
    final TextStyle targetFuriganaTextStyle = style == null
        ? TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 0.5,
            color: targetColor,
          )
        : TextStyle(
            fontSize: (style!.fontSize ?? 14) * 0.5,
            color: style!.color,
          );
    final TextStyle markedTextStyle = style == null
        ? TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
            color: markedColor,
          )
        : TextStyle(fontSize: style!.fontSize, color: style!.color);
    final TextStyle targetTextStyle = style == null
        ? TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
            color: targetColor,
          )
        : TextStyle(fontSize: style!.fontSize, color: style!.color);
    final TextStyle textTextStyle = style == null
        ? TextStyle(
            fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 0.5,
            color: unmarkedColor,
          )
        : TextStyle(fontSize: style!.fontSize, color: style!.color);
    final TextStyle invisibleTextStyle = style == null
        ? TextStyle(
            fontSize: furiganaTextStyle.fontSize,
            color: Colors.transparent,
          )
        : TextStyle(
            fontSize: furiganaTextStyle.fontSize,
            color: Colors.transparent,
          );

    //try {
    int i = 0;
    for (; i < text.length;) {
      if (queue.isEmpty) break;

      final String currentText = queue.first.text;
      bool hasFurigana = false;
      String japText = '';
      String furigana = '';

      if (currentText[0] == text[i]) {
        if (currentText ==
            text.substring(i, min(text.length, i + currentText.length))) {
          hasFurigana = true;
          if (currentText ==
              text.substring(i, min(text.length, i + currentText.length))) {
            japText = currentText;
          } else {
            int matchIndex = text
                .substring(i)
                .indexOf(currentText[currentText.length - 1]);
            if (matchIndex == -1) {
              matchIndex = text.length - 1;
            } else {
              matchIndex = min(text.length, matchIndex);
            }
            japText = text.substring(i, i + matchIndex + 1);
          }

          furigana = queue.first.furigana ?? '';
          i += japText.length;
          queue.removeFirst();
        } else {
          hasFurigana = true;

          //The current one did not match any word in the sentence then
          // we replace the part in the sentence that is incorrect.
          final Token? nextWord = queue.length >= 2 ? queue.elementAt(1) : null;
          int? nextWordIndex = nextWord == null
              ? null
              : text.substring(i).indexOf(nextWord.text);

          if (nextWordIndex != null &&
              nextWordIndex != -1 &&
              text
                  .substring(i, i + nextWordIndex - 1)
                  .contains(RegExp('[、。「」？！.]'))) {
            nextWordIndex = text
                .substring(i, i + nextWordIndex - 1)
                .indexOf(RegExp('[、。「」？！.]'));
          } else {
            nextWordIndex ??= text.substring(i).indexOf(RegExp('[、。「」？！.]'));
          }

          furigana = queue.first.furigana ?? '';
          japText = currentText;
          i += nextWordIndex;
          queue.removeFirst();
        }
      }
      if (hasFurigana) {
        bool isTarget = false;
        if (markTarget &&
            (japText.contains(target ?? '') ||
                japText.contains(
                  (target ?? '').getKanjis().reduce(
                    (String value, String element) => '[$value$element]',
                  ),
                ))) {
          isTarget = true;
        }
        final Color color = isTarget
            ? targetColor
            : (furigana.isEmpty ? unmarkedColor : markedColor);
        if (japText[0].isKanji() &&
            japText[japText.length - 1].isKanji() == false &&
            tokens.length != 1) {
          richTexts.add(
            RichText(
              text: TextSpan(
                style: TextStyle(color: color),
                children: <InlineSpan>[
                  TextSpan(
                    text: '$furigana\n',
                    style: isTarget
                        ? targetFuriganaTextStyle
                        : furiganaTextStyle,
                  ),
                  TextSpan(
                    text: japText,
                    style: isTarget ? targetTextStyle : textTextStyle,
                  ),
                ],
              ),
            ),
          );
        } else {
          richTexts.add(
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(color: color),
                children: <InlineSpan>[
                  TextSpan(
                    text: furigana + (furigana.isEmpty ? 'あ\n' : '\n'),
                    style: furigana.isEmpty
                        ? invisibleTextStyle
                        : furiganaTextStyle,
                  ),
                  TextSpan(text: japText, style: markedTextStyle),
                ],
              ),
            ),
          );
        }
      } else {
        richTexts.add(
          RichText(
            textAlign: textAlign,
            text: TextSpan(
              children: <InlineSpan>[
                TextSpan(text: 'あ\n', style: invisibleTextStyle),
                TextSpan(text: text[i], style: textTextStyle),
              ],
            ),
          ),
        );
        i++;
      }
    }
    richTexts.add(
      RichText(
        textAlign: textAlign,
        text: TextSpan(
          children: <InlineSpan>[
            TextSpan(text: 'あ\n', style: invisibleTextStyle),
            TextSpan(
              text: text.substring(i, text.length),
              style: textTextStyle,
            ),
          ],
        ),
      ),
    );
    //    } catch (ex) {
    //      throw ex;
    //    }

    return Wrap(
      alignment: alignment,
      runAlignment: alignment,
      children: richTexts,
    );
    //return RichText(text: TextSpan(children: textSpanChildren));
  }
}
