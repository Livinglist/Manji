import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_tile.dart';
import 'package:material_ui/material_ui.dart';

class YearlyActivityPage extends StatefulWidget {
  const YearlyActivityPage({super.key, required this.dateToKanjisMap});

  final Map<DateTime, List<Kanji>> dateToKanjisMap;

  @override
  _YearlyActivityPageState createState() => _YearlyActivityPageState();
}

class _YearlyActivityPageState extends State<YearlyActivityPage> {
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  Map<DateTime, List<Kanji>> get dateToKanjisMap => widget.dateToKanjisMap;

  bool showShadow = false;

  @override
  void initState() {
    super.initState();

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
        titleSpacing: 0,
        elevation: showShadow ? 8 : 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0),
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 24,
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 13,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children:
                  <String>[
                        '',
                        'Jan',
                        'Feb',
                        'Mar',
                        'Apr',
                        'May',
                        'Jun',
                        'Jul',
                        'Aug',
                        'Sep',
                        'Oct',
                        'Nov',
                        'Dec',
                      ]
                      .map(
                        (String e) => Center(
                          child: Text(
                            e,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
        ),
      ),
      body: ActivityGridView(
        scrollController: scrollController,
        scaffoldKey: scaffoldKey,
        dateToKanjisMap: dateToKanjisMap,
      ),
    );
  }
}

class ActivityGridView extends StatelessWidget {
  const ActivityGridView({
    super.key,
    required this.scrollController,
    required this.dateToKanjisMap,
    required this.scaffoldKey,
  });

  final ScrollController scrollController;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final Map<DateTime, List<Kanji>> dateToKanjisMap;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 13,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      controller: scrollController,
      children: <Widget>[...buildChildren(context), const SizedBox(height: 12)],
    );
  }

  List<Widget> buildChildren(BuildContext context) {
    final Map<int, List<Kanji>> kanjisByYears = <int, List<Kanji>>{};
    final List<Widget> children = <Widget>[];

    for (final DateTime date in dateToKanjisMap.keys) {
      if (kanjisByYears.containsKey(date.year) == false) {
        kanjisByYears[date.year] = <Kanji>[...dateToKanjisMap[date]!];
      } else {
        kanjisByYears[date.year]!.addAll(dateToKanjisMap[date]!);
      }
    }

    for (final int i
        in kanjisByYears.keys.isEmpty
              ? <int>[DateTime.now().year]
              : kanjisByYears.keys.toList()
          ..sort((int a, int b) => a.compareTo(b))) {
      for (final int d in Iterable<int>.generate(31)) {
        children.add(
          SizedBox(
            height: 12,
            width: 12,
            child: Center(
              child: Text(
                (d + 1).toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
        for (final int m in Iterable<int>.generate(12)) {
          final DateTime date = DateTime(i, m + 1, d + 1);
          if (dateToKanjisMap.containsKey(date)) {
            children.add(
              Material(
                elevation: 8,
                child: InkWell(
                  onTap: () => showModalBottomSheet(
                    context,
                    date,
                    dateToKanjisMap[date]!,
                  ),
                  child: Container(
                    height: 12,
                    width: 12,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            );
          } else {
            children.add(
              Material(
                elevation: 2,
                child: Container(height: 12, width: 12, color: Colors.grey),
              ),
            );
          }
        }
      }
    }

    return children;
  }

  void showModalBottomSheet(
    BuildContext context,
    DateTime date,
    List<Kanji> kanjis,
  ) {
    final List<String> months = <String>[
      'Jan.',
      'Feb.',
      'Mar.',
      'Apr.',
      'May',
      'Jun.',
      'Jul.',
      'Aug.',
      'Sep.',
      'Oct.',
      'Nov.',
      'Dec.',
    ];
    scaffoldKey.currentState!.showBottomSheet(
      (BuildContext context) {
        return Material(
          elevation: 8,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          color: Theme.of(context).primaryColor,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            height: 500,
            child: Column(
              children: <Widget>[
                const SizedBox(
                  height: 36,
                  child: Center(
                    child: Icon(
                      FontAwesomeIcons.horizontalRule,
                      size: 36,
                      color: Colors.white70,
                    ),
                  ),
                ),
                SizedBox(
                  height: 464,
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(2),
                          child: Center(
                            child: Text(
                              '${months[date.month]} ${toDayString(date.day)} '
                              '${date.year}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                        ...kanjis.map(
                          (Kanji kanji) => KanjiListTile(kanji: kanji),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      elevation: 8,
    );
  }

  String toDayString(int day) {
    if (day > 3) {
      return '${day}th';
    } else {
      if (day == 1) return '1st';
      if (day == 2) return '2nd';
      if (day == 3) return '3rd';
    }
    return '';
  }
}
