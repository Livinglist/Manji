import 'package:flutter/foundation.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/progress_pages/yearly_activity_page.dart';
import 'package:material_ui/material_ui.dart';

class ActivityPanel extends StatelessWidget {
  ActivityPanel({super.key});

  static Map<DateTime, List<Kanji>> data = <DateTime, List<Kanji>>{};
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return buildView(context);
  }

  Widget buildView(BuildContext context) {
    final double width = MediaQuery.of(context).size.width / 40;
    return FutureBuilder<Map<DateTime, List<Kanji>>>(
      future: compute<List<Kanji>, Map<DateTime, List<Kanji>>>(
        convertTimeStampsToDateTimeMap,
        KanjiBloc.instance.allKanjisList,
      ),
      builder: (_, AsyncSnapshot<Map<DateTime, List<Kanji>>> snapshot) {
        if (snapshot.hasData) {
          final Map<DateTime, List<Kanji>> map = snapshot.data!;
          ActivityPanel.data = map;
          return Material(
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => YearlyActivityPage(dateToKanjisMap: map),
                ),
              ),
              child: SizedBox(
                height: 120,
                child: GridView.count(
                  controller: scrollController,
                  padding: const EdgeInsets.all(2),
                  childAspectRatio: 1,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                  scrollDirection: Axis.horizontal,
                  crossAxisCount: 10,
                  children: Iterable<Widget>.generate(316, (int index) {
                    final DateTime d = DateTime.now().subtract(
                      Duration(days: 315 - index),
                    );
                    final DateTime date = DateTime(d.year, d.month, d.day);
                    if (map.containsKey(date)) {
                      return Material(
                        elevation: 2,
                        child: Container(
                          height: width - 2,
                          width: width - 2,
                          color: Colors.redAccent,
                        ),
                      );
                    } else {
                      return Material(
                        elevation: 1,
                        child: Container(
                          height: width - 2,
                          width: width - 2,
                          color: Colors.grey,
                        ),
                      );
                    }
                  }).toList(),
                ),
              ),
            ),
          );
        }
        return Container();
      },
    );
  }
}

Map<DateTime, List<Kanji>> convertTimeStampsToDateTimeMap(List<Kanji> kanjis) {
  final Map<DateTime, List<Kanji>> map = <DateTime, List<Kanji>>{};
  for (final Kanji kanji in kanjis) {
    for (final int timeStamp in kanji.timeStamps) {
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timeStamp)
          .toLocal();
      dateTime = DateTime(dateTime.year, dateTime.month, dateTime.day);
      if (map.containsKey(dateTime) == false) map[dateTime] = <Kanji>[];
      if (map[dateTime]!.contains(kanji) == false) map[dateTime]!.add(kanji);
    }
  }
  return map;
}
