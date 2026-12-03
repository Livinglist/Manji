import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/components/spring_curve.dart';
import 'package:kanji_dictionary/ui/word_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class CompoundWordColumn extends StatelessWidget {
  CompoundWordColumn({required this.scaffoldContext, required this.kanji})
    : super(key: UniqueKey());

  final Kanji kanji;
  final BuildContext scaffoldContext;

  @override
  Widget build(BuildContext context) {
    return buildCompoundWordColumn(context);
  }

  Widget buildCompoundWordColumn(BuildContext context) {
    final List<Widget> onyomiGroup = <Widget>[];
    final List<Widget> kunyomiGroup = <Widget>[];
    final List<Widget> onyomiVerbGroup = <Widget>[];
    final List<Widget> kunyomiVerbGroup = <Widget>[];

    final List<String> onyomis = kanji.onyomi
        .where((String s) => s.contains('-') == false)
        .toList();
    final List<String> kunyomis = kanji.kunyomi
        .where((String s) => s.contains('-') == false)
        .toList();

    final List<Word> onyomiWords = Set<Word>.from(kanji.onyomiWords).toList();
    onyomis.sort((String a, String b) => b.length.compareTo(a.length));
    for (final String onyomi in onyomis) {
      final List<Word> words = List<Word>.from(
        onyomiWords.where(
          (Word onyomiWord) => onyomiWord.wordFurigana.contains(
            onyomi.replaceAll('.', '').replaceAll('-', ''),
          ),
        ),
      );

      onyomiWords.removeWhere(words.contains);
      final Stack tileTitle = Stack(
        children: <Widget>[
          Positioned.fill(
            child: Row(
              children: <Widget>[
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.white),
              onPressed: () =>
                  showCustomBottomSheet(yomi: onyomi, isOnyomi: true),
            ),
          ),
        ],
      );

      final List<Widget> tileChildren = <Widget>[];

      for (final Word word in words) {
        tileChildren
          ..add(
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => WordDetailPage(word: word),
                  ),
                );
              },
              onLongPress: () {
                showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => ListTile(
                    title: Text('Delete from $onyomi'),
                    onTap: () {
                      kanji.onyomiWords.remove(word);
                      KanjiBloc.instance.updateKanji(kanji, isDeleted: true);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
              title: FuriganaText(
                text: word.wordText,
                tokens: <Token>[
                  Token(text: word.wordText, furigana: word.wordFurigana),
                ],
                style: const TextStyle(fontSize: 24),
              ),
              subtitle: Text(
                word.meanings,
                style: const TextStyle(color: Colors.white54),
              ),
            ),
          )
          ..add(const Divider(height: 0, indent: 8, endIndent: 8));
      }

      if (words.isEmpty) {
      } else {
        tileChildren.removeLast();
      }

      if (onyomi.contains(RegExp('[.-]'))) {
        if (onyomiVerbGroup.isNotEmpty) {
          onyomiVerbGroup.add(
            Padding(padding: const EdgeInsets.only(top: 12), child: tileTitle),
          );
        } else {
          onyomiVerbGroup.add(tileTitle);
        }
        onyomiVerbGroup.addAll(tileChildren);
      } else {
        if (onyomiGroup.isNotEmpty) {
          onyomiGroup.add(
            Padding(padding: const EdgeInsets.only(top: 12), child: tileTitle),
          );
        } else {
          onyomiGroup.add(tileTitle);
        }
        onyomiGroup.addAll(tileChildren);
      }
    }

    final List<Word> kunyomiWords = Set<Word>.from(kanji.kunyomiWords).toList();

    kunyomis.sort((String a, String b) => b.length.compareTo(a.length));

    for (final String kunyomi in kunyomis) {
      final List<Word> words = List<Word>.from(
        kunyomiWords.where(
          (Word kunyomiWord) => kunyomiWord.wordFurigana.contains(
            kunyomi.replaceAll('.', '').replaceAll('-', ''),
          ),
        ),
      );

      kunyomiWords.removeWhere(words.contains);

      final Stack tileTitle = Stack(
        children: <Widget>[
          Positioned.fill(
            child: Row(
              children: <Widget>[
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.white),
              onPressed: () =>
                  showCustomBottomSheet(yomi: kunyomi, isOnyomi: false),
            ),
          ),
        ],
      );

      final List<Widget> tileChildren = <Widget>[];

      for (final Word word in words) {
        tileChildren
          ..add(
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => WordDetailPage(word: word),
                  ),
                );
              },
              onLongPress: () {
                showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => ListTile(
                    title: Text('Delete from $kunyomi'),
                    onTap: () {
                      kanji.kunyomiWords.remove(word);
                      KanjiBloc.instance.updateKanji(kanji, isDeleted: true);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
              title: FuriganaText(
                text: word.wordText,
                tokens: <Token>[
                  Token(text: word.wordText, furigana: word.wordFurigana),
                ],
                style: const TextStyle(fontSize: 24),
              ),
              subtitle: Text(
                word.meanings,
                style: const TextStyle(color: Colors.white54),
              ),
            ),
          )
          ..add(const Divider(height: 0, indent: 8, endIndent: 8));
      }

      if (words.isEmpty) {
        // tileChildren.add(Container(
        //   height: 100,
        //   child: Center(
        //     child: Text(
        //       'No compound words found _(┐「ε:)_',
        //       style: TextStyle(color: Colors.white54),
        //     ),
        //   ),
        // ));
      } else {
        tileChildren.removeLast();
      }

      if (kunyomi.contains(RegExp('[.-]'))) {
        if (kunyomiVerbGroup.isNotEmpty) {
          kunyomiVerbGroup.add(
            Padding(padding: const EdgeInsets.only(top: 12), child: tileTitle),
          );
        } else {
          kunyomiVerbGroup.add(tileTitle);
        }
        kunyomiVerbGroup.addAll(tileChildren);
      } else {
        if (kunyomiGroup.isNotEmpty) {
          kunyomiGroup.add(
            Padding(padding: const EdgeInsets.only(top: 12), child: tileTitle),
          );
        } else {
          kunyomiGroup.add(tileTitle);
        }
        kunyomiGroup.addAll(tileChildren);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ...onyomiGroup,
        ...kunyomiGroup,
        Padding(
          padding: const EdgeInsets.all(12),
          child: Flex(
            direction: Axis.horizontal,
            children: <Widget>[
              const Flexible(flex: 4, child: Divider(color: Colors.white60)),
              Flexible(
                flex: 5,
                child: Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: 'どうし　　　　けいようし\n',
                          style: TextStyle(fontSize: 9, color: Colors.white),
                        ),
                        TextSpan(
                          text: '動詞 と 形容詞',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Flexible(flex: 4, child: Divider(color: Colors.white60)),
            ],
          ),
        ),
        if (onyomiVerbGroup.isEmpty && kunyomiVerbGroup.isEmpty)
          SizedBox(
            height: 100,
            width: MediaQuery.of(context).size.width,
            child: const Center(
              child: Text(
                'No related verbs found _(┐「ε:)_',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ...onyomiVerbGroup,
        ...kunyomiVerbGroup,
      ],
    );
  }

  ///show modal bottom sheet where user can add words to onyomi or kunyomi
  void showCustomBottomSheet({required String yomi, required bool isOnyomi}) {
    final TextEditingController yomiTextEditingController =
        TextEditingController();
    final TextEditingController wordTextEditingController =
        TextEditingController();
    final TextEditingController meaningTextEditingController =
        TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    yomiTextEditingController.text = yomi.replaceFirst('.', '');

    showGeneralDialog(
      barrierLabel: 'Barrier',
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 300),
      context: scaffoldContext,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 368,
              margin: const EdgeInsets.only(top: 48, left: 12, right: 12),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                color: Theme.of(scaffoldContext).primaryColor,
              ),
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.disabled,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Text(
                            'Add a word to',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Container(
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
                                yomi,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextFormField(
                        validator: (String? str) {
                          if (str == null || str.isEmpty) {
                            return "Can't be empty";
                          }
                          return null;
                        },
                        controller: yomiTextEditingController,
                        decoration: InputDecoration(
                          focusColor: Colors.white,
                          labelText: isOnyomi ? 'Onyomi' : 'Kunyomi',
                          labelStyle: const TextStyle(color: Colors.white70),
                          border: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          enabledBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white70),
                          ),
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        minLines: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextFormField(
                        validator: (String? str) {
                          if (str == null || str.isEmpty) {
                            return "Can't be empty";
                          }
                          return null;
                        },
                        controller: wordTextEditingController,
                        decoration: const InputDecoration(
                          focusColor: Colors.white,
                          labelText: 'Word',
                          labelStyle: TextStyle(color: Colors.white70),
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white70),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        minLines: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextFormField(
                        validator: (String? str) {
                          if (str == null || str.isEmpty) {
                            return "Can't be empty";
                          }
                          return null;
                        },
                        controller: meaningTextEditingController,
                        decoration: const InputDecoration(
                          focusColor: Colors.white,
                          labelText: 'Meaning',
                          labelStyle: TextStyle(color: Colors.white70),
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white70),
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                        minLines: 1,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        width: MediaQuery.of(scaffoldContext).size.width - 24,
                        height: 42,
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        child: ElevatedButton(
                          child: const Text(
                            'Add',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              if (isOnyomi) {
                                kanji.onyomiWords.add(
                                  Word(
                                    wordText: wordTextEditingController.text,
                                    wordFurigana:
                                        yomiTextEditingController.text,
                                    meanings: meaningTextEditingController.text,
                                  ),
                                );
                              } else {
                                kanji.kunyomiWords.add(
                                  Word(
                                    wordText: wordTextEditingController.text,
                                    wordFurigana:
                                        yomiTextEditingController.text,
                                    meanings: meaningTextEditingController.text,
                                  ),
                                );
                              }
                            }
                            Navigator.pop(scaffoldContext);
                            KanjiBloc.instance.updateKanji(kanji);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, Animation<double> anim, __, Widget child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(
                CurvedAnimation(parent: anim, curve: SpringCurve.underDamped),
              ),
          child: child,
        );
      },
    );
  }
}
