import 'package:kanji_dictionary/models/word.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:material_ui/material_ui.dart';

class WordCard extends StatefulWidget {
  const WordCard({
    super.key,
    required this.wordText,
    required this.wordFurigana,
    this.word,
  });

  final Word? word;
  final String wordText;
  final String wordFurigana;

  @override
  State<StatefulWidget> createState() => WordCardState();
}

class WordCardState extends State<WordCard>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  Tween<double> tween = Tween<double>(begin: 0, end: 1);

  @override
  void initState() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    //Future.doWhile(startAnimation);
    super.initState();
    animationController.forward();
  }

  Future<bool> startAnimation() {
    if (mounted) {
      animationController.forward();
      return Future<bool>.value(false);
    }
    return Future<bool>.value(true);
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
        return Opacity(
          opacity: tween.animate(animationController).value,
          child: InkWell(
            onTap: () {
              // Navigator.push(context,
              // MaterialPageRoute<void>(builder:
              // (_)=>WordDetailPage(word: )));
            },
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Column(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: FuriganaText(
                            text: widget.wordText,
                            tokens: <Token>[
                              Token(
                                text: widget.wordText,
                                furigana: widget.wordFurigana,
                              ),
                            ],
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
