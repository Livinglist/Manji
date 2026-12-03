import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/search_bloc.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_tile.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:kanji_dictionary/ui/radicals_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vibration/vibration.dart';

double _filterPanelHeight = 140;

class SearchResultPage extends StatefulWidget {
  const SearchResultPage({this.text, this.radicals, super.key})
    : assert(text != null || radicals != null, 'A search query is required');

  final String? text;
  final String? radicals;

  @override
  State<SearchResultPage> createState() => _SearchResultPageState();
}

class _SearchResultPageState extends State<SearchResultPage>
    with SingleTickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  final SearchBloc searchBloc = SearchBloc();
  final Map<int, bool> jlptMap = <int, bool>{
    1: false,
    2: false,
    3: false,
    4: false,
    5: false,
  };
  final Map<int, bool> gradeMap = <int, bool>{
    0: false, //Junior High
    1: false,
    2: false,
    3: false,
    4: false,
    5: false,
    6: false,
  };
  late final AnimationController animationController;
  Map<String, bool> radicalsMap = <String, bool>{};
  bool showShadow = false;
  bool shouldVibrate = false;

  @override
  void initState() {
    scrollController.addListener(() {
      if (mounted) {
        if (scrollController.offset <= _filterPanelHeight) {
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
        animationController.value =
            scrollController.offset >= _filterPanelHeight
            ? 0
            : 1 - scrollController.offset / _filterPanelHeight;
      }
    });

    animationController = AnimationController(vsync: this, value: 1);

    radicalsMap = radicalsToMeaning.map(
      (String key, String value) => MapEntry<String, bool>(key, false),
    );

    if (widget.text != null) searchBloc.search(widget.text!);

    if (widget.radicals != null) {
      radicalsMap[widget.radicals!] = true;
      searchBloc.filter(jlptMap, gradeMap, radicalsMap);
    }

    Vibration.hasCustomVibrationsSupport().then((bool hasCoreHaptics) {
      setState(() {
        shouldVibrate = hasCoreHaptics;
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    animationController.dispose();
    searchBloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: showShadow ? 8 : 0,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: StreamBuilder<List<Kanji>>(
              stream: searchBloc.results,
              builder: (BuildContext _, AsyncSnapshot<List<Kanji>> snapshot) {
                if (snapshot.hasData) {
                  final List<Kanji> kanjis = snapshot.data!;

                  return Center(child: Text('${kanjis.length} kanji found'));
                }
                return Container();
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: StreamBuilder<List<Kanji>>(
              stream: searchBloc.results,
              builder: (BuildContext _, AsyncSnapshot<List<Kanji>> snapshot) {
                if (snapshot.hasData) {
                  final List<Kanji> kanjis = snapshot.data!;

                  return kanjis.isNotEmpty
                      ? _KanjiListView(
                          kanjis: kanjis,
                          scrollController: scrollController,
                        )
                      : const Center(
                          child: Text(
                            'No results found _(┐「ε:)_',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: AnimatedBuilder(
              animation: animationController,
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Wrap(
                        spacing: 8,
                        children: <Widget>[
                          const SizedBox(width: 4),
                          for (final int n in jlptMap.keys)
                            FilterChip(
                              selected: jlptMap[n]!,
                              elevation: 4,
                              label: Text('N$n'),
                              onSelected: (bool val) {
                                if (shouldVibrate) {
                                  Vibration.cancel().then((_) {
                                    Vibration.vibrate(
                                      pattern: <int>[0, 5],
                                      intensities: <int>[200],
                                    );
                                  });
                                }

                                setState(() {
                                  jlptMap[n] = !jlptMap[n]!;
                                });

                                searchBloc.filter(
                                  jlptMap,
                                  gradeMap,
                                  radicalsMap,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Wrap(
                        spacing: 8,
                        children: <Widget>[
                          const SizedBox(width: 4),
                          for (final int g in gradeMap.keys)
                            FilterChip(
                              selected: gradeMap[g]!,
                              elevation: 4,
                              label: Text(getGradeStr(g)),
                              onSelected: (bool val) {
                                if (shouldVibrate) {
                                  Vibration.cancel().then((_) {
                                    Vibration.vibrate(
                                      pattern: <int>[0, 5],
                                      intensities: <int>[200],
                                    );
                                  });
                                }

                                setState(() {
                                  gradeMap[g] = !gradeMap[g]!;
                                });

                                searchBloc.filter(
                                  jlptMap,
                                  gradeMap,
                                  radicalsMap,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Wrap(
                        spacing: 8,
                        children: <Widget>[
                          const SizedBox(width: 4),
                          for (final String r
                              in radicalsMap.keys.toList().sublist(0, 4))
                            FilterChip(
                              selected: radicalsMap[r]!,
                              elevation: 4,
                              label: Text(r),
                              onSelected: (bool val) {
                                if (shouldVibrate) {
                                  Vibration.cancel().then((_) {
                                    Vibration.vibrate(
                                      pattern: <int>[0, 5],
                                      intensities: <int>[200],
                                    );
                                  });
                                }

                                setState(() {
                                  radicalsMap[r] = !radicalsMap[r]!;
                                });

                                searchBloc.filter(
                                  jlptMap,
                                  gradeMap,
                                  radicalsMap,
                                );
                              },
                            ),
                          for (final String r
                              in radicalsMap.keys
                                  .toList()
                                  .sublist(4)
                                  .where(
                                    (String element) => radicalsMap[element]!,
                                  ))
                            FilterChip(
                              selected: true,
                              elevation: 4,
                              label: Text(r),
                              onSelected: (bool val) {
                                if (shouldVibrate) {
                                  Vibration.cancel().then((_) {
                                    Vibration.vibrate(
                                      pattern: <int>[0, 5],
                                      intensities: <int>[200],
                                    );
                                  });
                                }

                                setState(() {
                                  radicalsMap[r] = !radicalsMap[r]!;
                                });

                                searchBloc.filter(
                                  jlptMap,
                                  gradeMap,
                                  radicalsMap,
                                );
                              },
                            ),
                          Hero(
                            tag: 'hero',
                            child: MaterialButton(
                              onPressed: showRadicalsDialog,
                              shape: const StadiumBorder(),
                              color: Colors.grey,
                              height: 32,
                              child: const Text('More Radicals'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              builder: (BuildContext _, Widget? child) {
                return Opacity(
                  opacity: animationController.value,
                  child: animationController.value <= 0 ? Container() : child,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void showRadicalsDialog() {
    Navigator.push<Map<String, bool>>(
      context,
      MaterialPageRoute<Map<String, bool>>(
        builder: (BuildContext _) => RadicalsPage(
          selectedRadicals: radicalsMap.keys
              .where((String element) => radicalsMap[element]!)
              .toList(),
        ),
      ),
    ).then((Map<String, bool>? value) {
      if (value != null) {
        setState(() {
          radicalsMap = value;
        });
        searchBloc.filter(jlptMap, gradeMap, radicalsMap);
      }
    });
  }

  static String getGradeStr(int grade) {
    if (grade > 3) {
      return '${grade}th';
    } else {
      switch (grade) {
        case 1:
          return '1st';
        case 2:
          return '2nd';
        case 3:
          return '3rd';
        case 0:
          return 'Junior High';
        default:
          throw Exception('Unmatched grade');
      }
    }
  }
}

class _KanjiListView extends StatelessWidget {
  const _KanjiListView({required this.kanjis, this.scrollController});

  final List<Kanji> kanjis;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = <Widget>[
      Container(height: _filterPanelHeight),
    ];
    for (final Kanji kanji in kanjis) {
      children
        ..add(
          Material(
            color: Theme.of(context).primaryColor,
            child: KanjiListTile(
              kanji: kanji,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (BuildContext _) => KanjiDetailPage(kanji: kanji),
                ),
              ),
            ),
          ),
        )
        ..add(const Divider(height: 0));
    }
    children
      ..removeLast()
      ..add(Container(height: _filterPanelHeight));

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      shrinkWrap: true,
      controller: scrollController,
      children: children,
    );
  }
}
