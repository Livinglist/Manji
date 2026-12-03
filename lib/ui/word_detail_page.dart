import 'package:flutter_tts/flutter_tts.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/bloc/sentence_bloc.dart';
import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:kanji_dictionary/ui/sentence_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class WordDetailPage extends StatefulWidget {
  const WordDetailPage({required this.word, super.key});

  final Word word;

  @override
  State<WordDetailPage> createState() => WordDetailPageState();
}

class WordDetailPageState extends State<WordDetailPage> {
  final SentenceBloc sentenceBloc = SentenceBloc();
  final ScrollController scrollController = ScrollController();
  final FlutterTts flutterTts = FlutterTts();
  double width = 0;
  double elevation = 0;
  bool showShadow = false;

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

    sentenceBloc.fetchSentencesByWords(widget.word.wordText);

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

    scrollController.addListener(() {
      if (mounted) {
        if (scrollController.offset >=
            scrollController.position.maxScrollExtent) {
          sentenceBloc.fetchMoreSentencesByWordFromJisho(widget.word.wordText);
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
            onPressed: () => flutterTts.speak(widget.word.wordText),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: FuriganaText(
                text: widget.word.wordText,
                tokens: <Token>[
                  Token(
                    text: widget.word.wordText,
                    furigana: widget.word.wordFurigana,
                  ),
                ],
                style: const TextStyle(fontSize: 24),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                widget.word.meanings,
                style: const TextStyle(color: Colors.white54, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
            if (widget.word.wordText.length > 1)
              SizedBox(
                width: width,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (final String kanjiStr in getKanjis(
                        widget.word.wordText,
                      ))
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(30),
                            ),
                            child: ColoredBox(
                              color: Colors.teal,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  splashColor: Colors.tealAccent,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (BuildContext _) =>
                                            KanjiDetailPage(kanjiStr: kanjiStr),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.transparent,
                                    child: Center(
                                      child: StreamBuilder<FontSelection>(
                                        key: ObjectKey(kanjiStr),
                                        stream:
                                            SettingsBloc.instance.fontSelection,
                                        initialData: SettingsBloc
                                            .instance
                                            .tempFontSelection,
                                        builder:
                                            (
                                              BuildContext _,
                                              AsyncSnapshot<FontSelection>
                                              snapshot,
                                            ) {
                                              final String kanji =
                                                  getSingleKanji(kanjiStr) ??
                                                  '';
                                              if (snapshot.hasData) {
                                                return Text(
                                                  kanji,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 24,
                                                    fontFamily:
                                                        snapshot.data ==
                                                            FontSelection
                                                                .handwriting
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
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            StreamBuilder<List<Sentence>>(
              stream: sentenceBloc.sentences,
              builder:
                  (BuildContext _, AsyncSnapshot<List<Sentence>> snapshot) {
                    if (snapshot.hasData) {
                      final List<Sentence> sentences = snapshot.data!;
                      final List<Widget> children = <Widget>[];
                      if (sentences.isEmpty) {
                        return const SizedBox(
                          height: 360,
                          child: Center(
                            child: Text(
                              'No example sentences found _(┐「ε:)_',
                              style: TextStyle(color: Colors.white38),
                            ),
                          ),
                        );
                      }
                      for (final Sentence sentence in sentences) {
                        children
                          ..add(
                            ListTile(
                              title: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: FuriganaText(
                                  markTarget: true,
                                  target: widget.word.wordText,
                                  text: sentence.text,
                                  tokens: sentence.tokens,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Text(
                                  sentence.englishText,
                                  style: const TextStyle(color: Colors.white54),
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (BuildContext _) =>
                                        SentenceDetailPage(sentence: sentence),
                                  ),
                                );
                              },
                            ),
                          )
                          ..add(
                            const Divider(height: 0, indent: 16, endIndent: 16),
                          );
                      }
                      return Column(
                        children: <Widget>[
                          ...children,
                          StreamBuilder<bool?>(
                            stream: sentenceBloc.isFetching,
                            initialData: false,
                            builder:
                                (
                                  BuildContext _,
                                  AsyncSnapshot<bool?> isFetchingSnapshot,
                                ) {
                                  if (isFetchingSnapshot.data == null) {
                                    return Container(height: 48);
                                  } else if (isFetchingSnapshot.data ?? false) {
                                    return const SizedBox(
                                      key: Key('ProgressIndicator'),
                                      height: 96,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }

                                  return Container(height: 48);
                                },
                          ),
                        ],
                      );
                    } else {
                      return const SizedBox(
                        height: 360,
                        child: Center(
                          child: Text(
                            '( ͡• ͜ʖ ͡•)',
                            style: TextStyle(color: Colors.white38),
                          ),
                        ),
                      );
                    }
                  },
            ),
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
                                KanjiListBloc.instance.addWord(
                                  kanjiList,
                                  widget.word,
                                );
                                ScaffoldMessenger.of(context)
                                    .hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${widget.word.wordText} has been added '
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

  List<String> getKanjis(String str) {
    final List<String> kanjis = <String>[];
    for (int i = 0; i < str.length; i++) {
      if (str.codeUnitAt(i) > 12543 && !kanjis.contains(str[i])) {
        kanjis.add(str[i]);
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
