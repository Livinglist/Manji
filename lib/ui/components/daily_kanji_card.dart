import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/components/chip_collections.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class DailyKanjiCard extends StatefulWidget {
  const DailyKanjiCard({super.key});
  @override
  State<StatefulWidget> createState() => DailyKanjiCardState();
}

class DailyKanjiCardState extends State<DailyKanjiCard>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child: StreamBuilder<Kanji>(
        stream: KanjiBloc.instance.randomKanji,
        builder: (BuildContext _, AsyncSnapshot<Kanji> snapshot) {
          if (snapshot.hasData) {
            final Kanji kanji = snapshot.data!;
            return Container(
              decoration: const BoxDecoration(
                boxShadow: <BoxShadow>[
                  BoxShadow(color: Colors.black54, blurRadius: 8),
                ],
                color: Colors.white,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  splashColor: Colors.grey,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) =>
                            KanjiDetailPage(kanji: kanji),
                      ),
                    );
                  },
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Flex(
                        direction: Axis.horizontal,
                        children: <Widget>[
                          Flexible(
                            child: Center(
                              child: Stack(
                                children: <Widget>[
                                  Positioned.fill(
                                    child: Image.asset('data/matts.png'),
                                  ),
                                  Align(
                                    child: Center(
                                      child: Hero(
                                        tag: '',
                                        child: Text(
                                          kanji.kanji,
                                          style: const TextStyle(
                                            fontFamily: 'strokeOrders',
                                            fontSize: 128,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Wrap(
                                  children: <Widget>[
                                    if (kanji.jlpt != 0)
                                      Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Colors.grey,
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(5),
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Text(
                                              'N${kanji.jlpt}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      Container(),
                                    GradeChip(
                                      grade: kanji.grade,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      const TextSpan(
                                        text: '意味 ',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: kanji.meaning,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      const TextSpan(
                                        text: '使用頻度 ',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: kanji.frequency.toString(),
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }
}
