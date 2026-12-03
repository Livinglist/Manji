import 'package:flutter_tts/flutter_tts.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_tile.dart';
import 'package:kanji_dictionary/utils/string_extension.dart';
import 'package:material_ui/material_ui.dart';

class SentenceDetailPage extends StatefulWidget {
  const SentenceDetailPage({required this.sentence, super.key});

  final Sentence sentence;

  @override
  State<SentenceDetailPage> createState() => SentenceDetailPageState();
}

class SentenceDetailPageState extends State<SentenceDetailPage> {
  final ScrollController scrollController = ScrollController();
  final FlutterTts flutterTts = FlutterTts();
  bool showShadow = false;
  late double width;

  @override
  void initState() {
    flutterTts
      ..setIosAudioCategory(
        IosTextToSpeechAudioCategory.playAndRecord,
        <IosTextToSpeechAudioCategoryOptions>[
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
      )
      ..setLanguage('ja');

    scrollController.addListener(() {
      if (mounted) {
        if (scrollController.offset <= 0) {
          setState(() {
            showShadow = false;
          });
        } else if (showShadow == false) {
          setState(() {
            showShadow = true;
          });
        }
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: showShadow ? 8 : 0,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => flutterTts.speak(widget.sentence.text),
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add, size: 28),
            onPressed: onAddPressed,
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: FuriganaText(
                text: widget.sentence.text,
                tokens: widget.sentence.tokens,
                style: const TextStyle(fontSize: 22),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                widget.sentence.englishText,
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ),
            for (final Kanji kanji
                in widget.sentence.text
                    .getKanjis()
                    .map((String e) => KanjiBloc.instance.allKanjisMap[e])
                    .whereType<Kanji>())
              KanjiListTile(kanji: kanji),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void onAddPressed() {
    showDialog<void>(
      context: context,
      builder: (BuildContext _) {
        return Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Material(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: StreamBuilder<List<KanjiList>>(
                stream: KanjiListBloc.instance.kanjiLists,
                builder:
                    (BuildContext _, AsyncSnapshot<List<KanjiList>> snapshot) {
                      if (snapshot.hasData) {
                        final List<KanjiList> kanjiLists = snapshot.data!;

                        if (kanjiLists.isEmpty) {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                              child: Text(
                                "You don't have any list yet.",
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          itemBuilder: (BuildContext _, int index) {
                            final KanjiList kanjiList = kanjiLists[index];

                            String subtitle = '';

                            if (kanjiList.kanjiCount > 0) {
                              subtitle += '${kanjiList.kanjiCount} Kanji';
                            }

                            if (kanjiList.wordCount > 0) {
                              subtitle +=
                                  '${subtitle.isEmpty ? '' : ', '}'
                                  '${kanjiList.wordCount} Words';
                            }

                            if (kanjiList.wordCount == 1) {
                              subtitle = subtitle.substring(
                                0,
                                subtitle.length - 1,
                              );
                            }

                            if (kanjiList.sentenceCount > 0) {
                              subtitle +=
                                  '${subtitle.isEmpty ? '' : ', '}'
                                  '${kanjiList.sentenceCount} Sentences';
                            }

                            if (kanjiList.sentenceCount == 1) {
                              subtitle = subtitle.substring(
                                0,
                                subtitle.length - 1,
                              );
                            }

                            if (subtitle.isEmpty) {
                              subtitle = 'Empty';
                            }

                            return ListTile(
                              title: Text(
                                kanjiLists[index].name,
                                style: const TextStyle(color: Colors.black),
                              ),
                              subtitle: Text(subtitle),
                              onTap: () {
                                Navigator.pop(context);
                                KanjiListBloc.instance.addSentence(
                                  kanjiList,
                                  widget.sentence,
                                );
                                ScaffoldMessenger.of(context)
                                    .hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'This sentence has been added '
                                      'to ${kanjiList.name}',
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                    ),
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .secondary,
                                    action: SnackBarAction(
                                      label: 'Dismiss',
                                      onPressed: () =>
                                          ScaffoldMessenger.of(context)
                                              .hideCurrentSnackBar(),
                                      textColor: Colors.blueGrey,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          separatorBuilder: (BuildContext _, int index) =>
                              const Divider(height: 0),
                          itemCount: kanjiLists.length,
                        );
                      } else {
                        return Container();
                      }
                    },
              ),
            ),
          ),
        );
      },
    );
  }

  List<String> getKanjis(List<Token> tokens) {
    final List<String> kanjis = <String>[];
    for (final Token token in tokens) {
      for (int i = 0; i < token.text.length; i++) {
        if (token.text.codeUnitAt(i) > 12543) {
          if (!kanjis.contains(token.text[i])) kanjis.add(token.text[i]);
        }
      }
    }
    return kanjis;
  }

  List<Kanji> getKanjiInfos(List<Token> tokens) {
    final List<String> kanjiStrs = <String>[];
    final List<Kanji> kanjis = <Kanji>[];
    for (final Token token in tokens) {
      for (int i = 0; i < token.text.length; i++) {
        final String currentStr = token.text[i];
        if (token.text.codeUnitAt(i) > 12543 &&
            !kanjiStrs.contains(currentStr)) {
          kanjiStrs.add(currentStr);
          final Kanji? kanjiInfo = KanjiBloc.instance.getKanjiInfo(currentStr);
          if (kanjiInfo != null) kanjis.add(kanjiInfo);
        }
      }
    }
    return kanjis;
  }

  String? getSingleKanji(String text) {
    for (int i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) > 12543) {
        return text[i];
      }
    }
    return null;
  }
}
