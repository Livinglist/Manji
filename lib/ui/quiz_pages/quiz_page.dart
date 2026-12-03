import 'dart:math' show Random;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/incorrect_question_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/ui/components/snack_bar_collections.dart';
import 'package:kanji_dictionary/ui/quiz_pages/incorrect_question_page.dart';
import 'package:kanji_dictionary/ui/quiz_pages/quiz_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  static const TextStyle actionTextStyle = TextStyle(color: Colors.blue);
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  bool showShadow = false;

  @override
  void initState() {
    super.initState();

    iqBloc.getAllIncorrectQuestions();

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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        title: const Text('クイズ'),
        elevation: showShadow ? 8 : 0,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              height: kToolbarHeight,
              child: StreamBuilder<List<Question>>(
                stream: iqBloc.incorrectQuestions,
                builder: (_, AsyncSnapshot<List<Question>> snapshot) {
                  if (snapshot.hasData) {
                    return Center(
                      child: Text(
                        snapshot.data!.length.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                    );
                  }
                  return Container();
                },
              ),
            ),
          ),
          IconButton(
            icon: const Icon(FontAwesomeIcons.backpack),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const IncorrectQuestionsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<KanjiList>>(
        stream: KanjiListBloc.instance.kanjiLists,
        builder: (_, AsyncSnapshot<List<KanjiList>> snapshot) {
          if (snapshot.hasData) {
            final List<KanjiList> kanjiLists = snapshot.data!;

            final List<Widget> children = buildChildren(kanjiLists);

            return ListView(
              controller: scrollController,
              children: <Widget>[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Wrap(
                    runSpacing: 12,
                    spacing: 12,
                    children: <Widget>[
                      const SizedBox(width: 12),
                      for (final int n in <int>[5, 4, 3, 2, 1])
                        ActionChip(
                          elevation: 4,
                          label: Text('N$n'),
                          onPressed: () => showJLPTAmountDialog(n, 'N$n Kanji'),
                        ),
                    ],
                  ),
                ),
                if (children.isEmpty)
                  SizedBox(
                    height: 200,
                    width: MediaQuery.of(context).size.width,
                    child: const Center(
                      child: Text(
                        'Your own lists will also show up here (´・ω・`)',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                if (children.isNotEmpty) const Divider(height: 0),
                ...children,
              ],
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }

  List<Widget> buildChildren(List<KanjiList> kanjiLists) {
    if (kanjiLists.isEmpty) return <Widget>[];
    final List<Widget> children = <Widget>[];
    for (final KanjiList kanjiList in kanjiLists) {
      children
        ..add(
          ListTile(
            title: Text(
              kanjiList.name,
              style: const TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              '${kanjiList.kanjiCount} Kanji',
              style: TextStyle(
                color: Theme.of(context).primaryColor == Colors.black
                    ? Colors.white60
                    : Colors.black54,
              ),
            ),
            onTap: () {
              if (kanjiList.kanjiCount != 0) {
                showAmountDialog(
                  kanjiList.kanjiStrs
                      .where((String e) => e.length == 1)
                      .map(
                        (String str) => KanjiBloc.instance.allKanjisMap[str]!,
                      )
                      .toList(),
                  kanjiList.name,
                );
              } else {
                ScaffoldMessenger.of(context)
                    .showSnackBar(WarningSnackBar(message: 'List is empty.'));
              }
            },
          ),
        )
        ..add(const Divider(height: 0));
    }

    children.removeLast();

    return children;
  }

  void showJLPTAmountDialog(int jlpt, String title) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (_) {
        return CupertinoActionSheet(
          title: Text(title),
          actions: <Widget>[
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => QuizDetailPage(jlpt: jlpt, jlptAmount: 0),
                  ),
                );
              },
              child: Text('All of N$jlpt Kanji', style: actionTextStyle),
            ),
            CupertinoActionSheetAction(
              onPressed: () => onJLPTAmountPressed(jlpt, 100),
              child: const Text('100 kanji', style: actionTextStyle),
            ),
            CupertinoActionSheetAction(
              onPressed: () => onJLPTAmountPressed(jlpt, 50),
              child: const Text('50 kanji', style: actionTextStyle),
            ),
            CupertinoActionSheetAction(
              onPressed: () => onJLPTAmountPressed(jlpt, 20),
              child: const Text('20 kanji', style: actionTextStyle),
            ),
            CupertinoActionSheetAction(
              onPressed: () => onJLPTAmountPressed(jlpt, 10),
              child: const Text('10 kanji', style: actionTextStyle),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel', style: actionTextStyle),
          ),
        );
      },
    );
  }

  void onJLPTAmountPressed(int jlpt, int amount) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => QuizDetailPage(jlpt: jlpt, jlptAmount: amount),
      ),
    );
  }

  void showAmountDialog(List<Kanji> kanjis, String title) {
    if (kanjis.length <= 20) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => QuizDetailPage(kanjis: kanjis)),
      );
      return;
    }

    showCupertinoModalPopup<void>(
      context: context,
      builder: (_) {
        return CupertinoActionSheet(
          title: Text(title),
          actions: <Widget>[
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const QuizPage()),
                );
              },
              child: Text(
                'All of ${kanjis.length} kanji',
                style: actionTextStyle,
              ),
            ),
            if (kanjis.length >= 100)
              CupertinoActionSheetAction(
                onPressed: () => onAmountPressed(100, kanjis),
                child: const Text('100 kanji', style: actionTextStyle),
              ),
            if (kanjis.length >= 50)
              CupertinoActionSheetAction(
                onPressed: () => onAmountPressed(50, kanjis),
                child: const Text('50 kanji', style: actionTextStyle),
              ),
            CupertinoActionSheetAction(
              onPressed: () => onAmountPressed(20, kanjis),
              child: const Text('20 kanji', style: actionTextStyle),
            ),
            CupertinoActionSheetAction(
              onPressed: () => onAmountPressed(10, kanjis),
              child: const Text('10 kanji', style: actionTextStyle),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel', style: actionTextStyle),
          ),
        );
      },
    );
  }

  void onAmountPressed(int amount, List<Kanji> kanjis) {
    Navigator.pop(context);
    final int start = Random(DateTime.now().millisecondsSinceEpoch)
        .nextInt(kanjis.length - amount);
    final List<Kanji> temp = kanjis.sublist(start, start + amount);
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => QuizDetailPage(kanjis: temp)),
    );
  }
}
