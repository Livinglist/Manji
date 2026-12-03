import 'package:kanji_dictionary/bloc/sentence_bloc.dart';
import 'package:kanji_dictionary/models/kanji_card_content.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:material_ui/material_ui.dart';

export 'package:kanji_dictionary/models/kanji_card_content.dart';

class KanjiCard extends StatefulWidget {
  KanjiCard({required this.kanjiCardContent, Color? color, Key? key})
    : color = color ?? Colors.grey[700]!,
      super(key: key ?? UniqueKey());

  final KanjiCardContent kanjiCardContent;
  final Color color;

  @override
  KanjiCardState createState() => KanjiCardState();
}

class KanjiCardState extends State<KanjiCard> {
  final SentenceBloc sentenceBloc = SentenceBloc();
  late ContentType type;
  late Kanji kanji;
  bool kanjiDetailsDisplayed = false;

  @override
  void initState() {
    type = widget.kanjiCardContent.contentType;
    kanji = widget.kanjiCardContent.kanji;
    sentenceBloc.getRandomSentenceByKanji(kanji.kanji);

    super.initState();
  }

  @override
  void dispose() {
    sentenceBloc.dispose();
    super.dispose();
  }

  void switchContent() {
    setState(() {
      kanjiDetailsDisplayed = !kanjiDetailsDisplayed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 12,
      color: widget.color,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        splashColor: Colors.grey[600],
        onTap: switchContent,
        onDoubleTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => KanjiDetailPage(kanji: kanji),
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(microseconds: 600),
          child: kanjiDetailsDisplayed
              ? Container(
                  color: Colors.transparent,
                  height: MediaQuery.of(context).size.height * 0.6,
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: const Center(child: Flex(direction: Axis.vertical)),
                )
              : Container(
                  color: Colors.transparent,
                  height: MediaQuery.of(context).size.height * 0.6,
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: Center(
                    child: Flex(
                      mainAxisAlignment: MainAxisAlignment.center,
                      direction: Axis.vertical,
                      children: <Widget>[
                        if (type == ContentType.kanji)
                          Text(
                            kanji.kanji,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 64,
                            ),
                          ),
                        if (type == ContentType.meaning)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              kanji.meaning,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                              ),
                            ),
                          ),
                        if (type == ContentType.yomi)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              <String>[...kanji.onyomi, ...kanji.kunyomi]
                                  .where(
                                    (String s) => s.contains('.|-') == false,
                                  )
                                  .join(','),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
