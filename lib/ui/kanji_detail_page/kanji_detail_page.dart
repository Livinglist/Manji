import 'dart:math';

import 'package:app_review/app_review.dart';
import 'package:feature_discovery/feature_discovery.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/bloc/sentence_bloc.dart';
import 'package:kanji_dictionary/ui/components/fancy_icon_button.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/components/label_divider.dart';
import 'package:kanji_dictionary/ui/kana_detail_page.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/components/compound_word_column.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/components/kanji_block.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/components/kanji_info_column.dart';
import 'package:kanji_dictionary/ui/sentence_detail_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class KanjiDetailPage extends StatefulWidget {
  KanjiDetailPage({super.key, this.kanji, this.kanjiStr, String? tag})
    : assert(kanji != null || kanjiStr != null, 'Provide a kanji or its text.'),
      tag = tag ?? kanjiStr ?? kanji!.kanji;

  final Kanji? kanji;
  final String? kanjiStr;
  final String tag;

  @override
  State<StatefulWidget> createState() => _KanjiDetailPageState();
}

class _KanjiDetailPageState extends State<KanjiDetailPage>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final SentenceBloc sentenceBloc = SentenceBloc();
  late String kanjiStr;
  late bool isFaved;
  late bool isStared;
  late Kanji kanji;
  double elevation = 0;
  double opacity = 0;

  @override
  void initState() {
    animationController = AnimationController(
      vsync: this,
      lowerBound: 0,
      upperBound: 1.1,
    )..value = 1;
    kanjiStr = widget.kanjiStr ?? widget.kanji!.kanji;
    isFaved = KanjiBloc.instance.getIsFaved(kanjiStr);
    isStared = KanjiBloc.instance.getIsStared(kanjiStr);

    SchedulerBinding.instance.addPostFrameCallback((Duration duration) {
      FeatureDiscovery.discoverFeatures(context, const <String>{
        'wikitionary',
        'add_item',
        'more_radicals',
      });
    });

    super.initState();

    scrollController.addListener(() {
      if (mounted &&
          scrollController.offset ==
              scrollController.position.maxScrollExtent) {
        sentenceBloc.getMoreSentencesByKanji();
      }
    });

    scrollController.addListener(() {
      final double offset = scrollController.offset;
      if (mounted) {
        if (offset <= 0) {
          setState(() {
            elevation = 0;
            opacity = 0;
          });
        } else {
          setState(() {
            elevation = 8;
            if (offset > 200) {
              opacity = 1;
            } else {
              opacity = offset / 200;
            }
          });
        }
      }
    });

    scrollController.addListener(() {
      animationController.value = (190 - scrollController.offset) / 190;
    });

    sentenceBloc.getSentencesByKanji(kanjiStr);

    if (widget.kanjiStr != null) {
      KanjiBloc.instance.getKanjiInfoByKanjiStr(widget.kanjiStr!);
    }

    if (Random(DateTime.now().millisecondsSinceEpoch).nextBool()) {
      AppReview.isRequestReviewAvailable().then((bool isAvailable) {
        if (isAvailable) {
          AppReview.requestReview();
        }
      });
    }

    if (widget.kanji != null) KanjiBloc.instance.addSuggestion(widget.kanji!);
  }

  @override
  void dispose() {
    scrollController.dispose();
    sentenceBloc.dispose();
    KanjiBloc.instance.reset();
    super.dispose();
  }

  void onWikiPressed() {
    launchURL(kanji.kanji);
  }

  void onAddPressed() {
    showDialog<void>(
      context: context,
      builder: (_) {
        return Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Material(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: StreamBuilder<List<KanjiList>>(
                stream: KanjiListBloc.instance.kanjiLists,
                builder: (_, AsyncSnapshot<List<KanjiList>> snapshot) {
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
                      itemBuilder: (_, int index) {
                        final KanjiList kanjiList = kanjiLists[index];
                        final bool isInList = KanjiListBloc.instance.isInList(
                          kanjiList,
                          kanjiStr,
                        );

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
                          subtitle = subtitle.substring(0, subtitle.length - 1);
                        }

                        if (kanjiList.sentenceCount > 0) {
                          subtitle +=
                              '${subtitle.isEmpty ? '' : ', '}'
                              '${kanjiList.sentenceCount} Sentences';
                        }

                        if (kanjiList.sentenceCount == 1) {
                          subtitle = subtitle.substring(0, subtitle.length - 1);
                        }

                        if (subtitle.isEmpty) {
                          subtitle = 'Empty';
                        }

                        return ListTile(
                          title: Text(
                            kanjiLists[index].name,
                            style: TextStyle(
                              color: isInList ? Colors.black54 : Colors.black,
                            ),
                          ),
                          subtitle: Text(subtitle),
                          onTap: () {
                            Navigator.pop(context);
                            if (isInList) {
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'This kanji is already in '
                                    '${kanjiList.name}',
                                    style: const TextStyle(color: Colors.black),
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
                            } else {
                              KanjiListBloc.instance.addKanji(
                                kanjiList,
                                kanjiStr,
                              );
                              ScaffoldMessenger.of(context)
                                  .hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$kanjiStr has been added to '
                                    '${kanjiList.name}',
                                    style: const TextStyle(color: Colors.black),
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
                            }
                          },
                        );
                      },
                      separatorBuilder: (_, int index) =>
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

  String getAppBarInfo() {
    String str = '';
    if (kanji.jlpt != 0) {
      str += 'N${kanji.jlpt}';
    }

    if (kanji.grade >= 0) {
      if (kanji.grade > 3) {
        str += ' ${kanji.grade}th Grade';
      } else {
        switch (kanji.grade) {
          case 1:
            str += ' 1st Grade';
          case 2:
            str += ' 2nd Grade';
          case 3:
            str += ' 3rd Grade';
          case 0:
            str += ' Junior High';
          default:
            throw Exception('Unmatched grade');
        }
      }
    }

    return str.trim();
  }

  @override
  Widget build(BuildContext context) {
    final double kanjiBlockHeight = MediaQuery.of(context).size.width / 2 - 24;

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: elevation,
        title: Opacity(
          opacity: opacity,
          child: StreamBuilder<Kanji>(
            stream: KanjiBloc.instance.kanji,
            builder: (_, AsyncSnapshot<Kanji> snapshot) {
              if (snapshot.hasData || widget.kanji != null) {
                final Kanji kanji = widget.kanji == null
                    ? snapshot.data!
                    : widget.kanji!;
                this.kanji = kanji;
                return Text(kanji.kanji);
              } else {
                return Container();
              }
            },
          ),
        ),
        actions: <Widget>[
          DescribedFeatureOverlay(
            featureId: 'wikitionary',
            // Unique id that identifies this overlay.
            tapTarget: const IconButton(
              icon: Icon(FontAwesomeIcons.wikipediaW, size: 20),
              onPressed: null,
            ),
            // The widget that will be displayed as the tap target.
            title: const Text('More info'),
            description: const Text(
              'If you want more info on this kanji, '
              'Wikitionary is a good place to visit!',
            ),
            backgroundColor: Theme.of(context).primaryColor,
            child: IconButton(
              icon: const Icon(FontAwesomeIcons.wikipediaW, size: 20),
              onPressed: onWikiPressed,
            ),
          ),
          DescribedFeatureOverlay(
            featureId: 'add_item',
            // Unique id that identifies this overlay.
            tapTarget: const IconButton(
              icon: Icon(Icons.playlist_add, size: 28),
              onPressed: null,
            ),
            // The widget that will be displayed as the tap target.
            title: const Text('Add Kanji'),
            description: const Text('You can add kanji into list you created.'),
            backgroundColor: Theme.of(context).primaryColor,
            child: IconButton(
              icon: const Icon(Icons.playlist_add, size: 28),
              onPressed: onAddPressed,
            ),
          ),
          FancyIconButton(
            isFaved: isFaved,
            color: Colors.red,
            icon: Icons.favorite,
            iconBorder: Icons.favorite_border,
            onTapped: () {
              setState(() {
                isFaved = !isFaved;
              });
              if (isFaved) {
                KanjiBloc.instance.addFav(kanjiStr);
              } else {
                KanjiBloc.instance.removeFav(kanjiStr);
              }
            },
          ),
          IconButton(
            icon: AnimatedCrossFade(
              firstChild: const Icon(
                FontAwesomeIcons.solidBookmark,
                color: Colors.teal,
                size: 24,
              ),
              secondChild: const Icon(FontAwesomeIcons.bookmark),
              crossFadeState: isStared
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: const Duration(microseconds: 200),
            ),
            onPressed: () {
              setState(() {
                isStared = !isStared;
              });
              if (isStared) {
                KanjiBloc.instance.addStar(kanjiStr);
              } else {
                KanjiBloc.instance.removeStar(kanjiStr);
              }
            },
          ),
        ],
      ),
      body: ListView(
        controller: scrollController,
        children: <Widget>[
          AnimatedBuilder(
            animation: animationController,
            child: Flex(
              direction: Axis.horizontal,
              children: <Widget>[
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 360,
                        maxHeight: 360,
                      ),
                      decoration: const BoxDecoration(
                        boxShadow: <BoxShadow>[
                          BoxShadow(color: Colors.black54, blurRadius: 8),
                        ],
                        color: Colors.white,
                      ),
                      height: kanjiBlockHeight,
                      child: Center(
                        child: KanjiBlock(
                          kanjiStr: widget.kanjiStr ?? widget.kanji!.kanji,
                          scaleFactor: computeScaleFactor(
                            kanjiBlockHeight > 360 ? 360 : kanjiBlockHeight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: KanjiInfoColumn(
                    key: ObjectKey(widget.kanji ?? widget.kanjiStr),
                    kanji: widget.kanji,
                  ),
                ),
              ],
            ),
            builder: (_, Widget? child) {
              final double scale = 0.5 + 0.5 * animationController.value;
              return Opacity(
                opacity: animationController.value <= 1
                    ? animationController.value
                    : 1,
                child: Transform.scale(
                  scale: scale,
                  alignment: scale > 1
                      ? Alignment.centerLeft
                      : Alignment.center,
                  child: child,
                ),
              );
            },
          ),
          StreamBuilder<Kanji>(
            key: ObjectKey(widget.kanji ?? widget.kanjiStr),
            stream: KanjiBloc.instance.kanji,
            builder: (_, AsyncSnapshot<Kanji> snapshot) {
              if (snapshot.hasData || widget.kanji != null) {
                final Kanji kanji = widget.kanji == null
                    ? snapshot.data!
                    : widget.kanji!;
                this.kanji = kanji;
                return buildKanjiDetails(kanji);
              } else {
                return Container();
              }
            },
          ),
          StreamBuilder<List<Sentence>>(
            stream: sentenceBloc.sentences,
            builder: (_, AsyncSnapshot<List<Sentence>> snapshot) {
              if (snapshot.hasData) {
                final List<Sentence> sentences = snapshot.data!;
                final List<Widget> children = <Widget>[];
                if (sentences.isEmpty) {
                  return SizedBox(
                    height: 200,
                    width: MediaQuery.of(context).size.width,
                    child: const Center(
                      child: Text(
                        'No example sentences found _(┐「ε:)_',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                }
                for (final Sentence sentence in sentences) {
                  children
                    ..add(
                      ListTile(
                        title: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: FuriganaText(
                            markTarget: true,
                            target: kanji.kanji,
                            text: sentence.text,
                            tokens: sentence.tokens,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            sentence.englishText,
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  SentenceDetailPage(sentence: sentence),
                            ),
                          );
                        },
                      ),
                    )
                    ..add(const Divider(height: 0, indent: 16, endIndent: 16));
                }
                children.add(const SizedBox(height: 48));
                return Column(children: children);
              } else {
                return SizedBox(
                  height: 200,
                  width: MediaQuery.of(context).size.width,
                  child: const Center(
                    child: Text(
                      '_(┐「ε:)_',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget buildSectionLabel(String furigana, String title) {
    return LabelDivider(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: '$furigana\n',
              style: const TextStyle(fontSize: 9, color: Colors.white),
            ),
            TextSpan(
              text: title,
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildReadingChip(String reading, Yomikata yomikata) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        onTap: () {
          if (!reading.contains(RegExp(r'\.|-'))) {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => KanaDetailPage(reading, yomikata),
              ),
            );
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(5)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              reading,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildKanjiDetails(Kanji kanji) {
    return Row(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SizedBox(
            width: MediaQuery.of(context).size.width - 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    buildSectionLabel('いみ', '意味'),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        kanji.meaning,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                buildSectionLabel('よみ      かた', '読み方'),
                Wrap(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: FuriganaText(
                        text: '音読み',
                        tokens: <Token>[Token(text: '音読み', furigana: 'おんよみ')],
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    for (final String reading in kanji.onyomi)
                      if (!reading.contains('-'))
                        buildReadingChip(reading, Yomikata.onyomi),
                  ],
                ),
                const Divider(),
                Wrap(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: FuriganaText(
                        text: '訓読み',
                        tokens: <Token>[Token(text: '訓読み', furigana: 'くんよみ')],
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    for (final String reading in kanji.kunyomi)
                      if (!reading.contains('-'))
                        buildReadingChip(reading, Yomikata.kunyomi),
                  ],
                ),
                buildSectionLabel('たんご', '単語'),
                CompoundWordColumn(
                  scaffoldContext: scaffoldKey.currentContext!,
                  kanji: kanji,
                ),
                buildSectionLabel('れいぶん', '例文'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> launchURL(String targetKanji) async {
    final Uri url = Uri.https('en.wiktionary.org', '/wiki/$targetKanji');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.inAppWebView);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  static double computeScaleFactor(double width) {
    return width / 163.5;
  }
}
