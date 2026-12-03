import 'package:flutter/foundation.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/progress_pages/components/activity_panel.dart';
import 'package:kanji_dictionary/ui/progress_pages/components/progress_list_tile.dart';
import 'package:kanji_dictionary/ui/progress_pages/progress_detail_page.dart';
import 'package:material_ui/material_ui.dart';

///This is the page that displays lists created by users
class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  _ProgressPageState createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage>
    with TickerProviderStateMixin {
  final List<AnimationController> controllers = <AnimationController>[];
  late AnimationController panelAnimationController;
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController textEditingController = TextEditingController();
  final Map<int, List<Kanji>> jlptToKanjisMap = <int, List<Kanji>>{};
  final Map<int, Map<int, double>> jlptToValuesMap = <int, Map<int, double>>{
    1: <int, double>{},
    2: <int, double>{},
    3: <int, double>{},
    4: <int, double>{},
    5: <int, double>{},
  };

  bool showPanel = false;

  bool showShadow = false;

  double screenWidth = 0;
  double panelHeight = 120;

  @override
  void initState() {
    super.initState();

    panelAnimationController = AnimationController(
      vsync: this,
      lowerBound: 0,
      upperBound: 3,
    )..value = 1;

    for (final int index in <int>[0, 1, 2, 3, 4]) {
      controllers.add(
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 600),
        ),
      );

      computeJLPTProgress(5 - index).listen((double progress) {
        controllers[index].animateTo(progress);
      });
    }

    scrollController.addListener(() {
      panelAnimationController.value = (120 - scrollController.offset) / 120;
    });

    Future<void>.delayed(const Duration(milliseconds: 600), () {
      setState(() {
        showPanel = true;
      });
    });
  }

  @override
  void dispose() {
    for (final AnimationController c in controllers) {
      c.dispose();
    }
    panelAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: 8,
        title: FuriganaText(
          text: '進度',
          tokens: <Token>[Token(text: '進度', furigana: 'しんど')],
          style: const TextStyle(fontSize: 20),
        ),
        actions: const <Widget>[],
      ),
      body: StreamBuilder<List<KanjiList>>(
        stream: KanjiListBloc.instance.kanjiLists,
        builder: (_, AsyncSnapshot<List<KanjiList>> snapshot) {
          if (snapshot.hasData) {
            final List<KanjiList> kanjiLists = snapshot.data!;
            return ListView.separated(
              controller: scrollController,
              itemBuilder: (_, int index) {
                if (index == 0) {
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: showPanel ? 1 : 0,
                    child: AnimatedBuilder(
                      animation: panelAnimationController,
                      child: ActivityPanel(),
                      builder: (_, Widget? child) {
                        return Transform.scale(
                          origin: const Offset(0, 60),
                          scale: panelAnimationController.value,
                          child: SizedBox(height: panelHeight, child: child),
                        );
                      },
                    ),
                  );
                }

                index--;
                if (index < 5) {
                  final int jlpt = 5 - index;

                  return AnimatedBuilder(
                    animation: controllers[index],
                    builder: (_, __) {
                      return ProgressListTile(
                        title: 'N$jlpt',
                        progress: controllers[index].value,
                        studiedTimes: jlptToValuesMap[jlpt],
                        totalStudiedPercentage: jlptToKanjisMap[jlpt] == null
                            ? 0
                            : jlptToKanjisMap[jlpt]!
                                      .where(
                                        (Kanji kanji) =>
                                            kanji.timeStamps.isNotEmpty,
                                      )
                                      .length /
                                  jlptToKanjisMap[jlpt]!.length *
                                  100,
                        onTap: () {
                          final int totalStudied = jlptToKanjisMap[jlpt]!
                              .where(
                                (Kanji kanji) => kanji.timeStamps.isNotEmpty,
                              )
                              .length;
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressDetailPage(
                                kanjis: jlptToKanjisMap[jlpt]!,
                                title: 'N$jlpt',
                                totalStudied: totalStudied,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                }
                final KanjiList kanjiList = kanjiLists[index - 5];
                final List<Kanji> kanjis = kanjiList.kanjiStrs
                    .where((String e) => e.length == 1)
                    .map((String str) => KanjiBloc.instance.allKanjisMap[str]!)
                    .toList();

                return ProgressListTile(
                  title: kanjiList.name,
                  progress: computeListProgress(kanjis),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ProgressDetailPage(
                          kanjis: kanjis,
                          title: kanjiList.name,
                        ),
                      ),
                    );
                  },
                );
              },
              separatorBuilder: (_, int index) => const Divider(height: 0),
              itemCount: 1 + 5 + kanjiLists.length,
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }

  double computeListProgress(List<Kanji> kanjis) {
    final int total = kanjis.length;
    if (total == 0) return 0;
    int studied = 0;
    for (final Kanji kanji in kanjis) {
      if (kanji.timeStamps.isNotEmpty) {
        studied += 1;
      }
    }
    return studied / total;
  }

  Stream<double> computeJLPTProgress(int jlpt) async* {
    double progress = 0;
    int total = 0;
    int iterated = 0;
    final List<Kanji> kanjis = await compute<List<dynamic>, List<Kanji>>(
      getTargetedKanjis,
      <dynamic>[jlpt, KanjiBloc.instance.allKanjisList],
    );
    jlptToKanjisMap[jlpt] = kanjis;
    total = kanjis.length;
    for (final Kanji kanji in kanjis) {
      progress = (++iterated) / total;
      yield progress;

      if (kanji.timeStamps.isNotEmpty) {
        for (final int timeCount in Iterable<int>.generate(
          kanji.timeStamps.length,
        )) {
          if (jlptToValuesMap[jlpt]!.containsKey(timeCount + 1) == false) {
            jlptToValuesMap[jlpt]![timeCount + 1] = 1 / total;
          } else {
            jlptToValuesMap[jlpt]![timeCount + 1] =
                (jlptToValuesMap[jlpt]![timeCount + 1]! * total + 1) / total;
          }
        }
      }
    }
  }
}

List<Kanji> getTargetedKanjis(List<dynamic> params) {
  final List<Kanji> kanjis = params[1] as List<Kanji>;
  final int jlpt = params[0] as int;
  return kanjis.where((Kanji kanji) {
    return kanji.jlpt == jlpt;
  }).toList();
}
