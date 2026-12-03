import 'package:feature_discovery/feature_discovery.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/components/chip_collections.dart';
import 'package:kanji_dictionary/ui/components/label_divider.dart';
import 'package:kanji_dictionary/ui/search_result_page.dart';
import 'package:material_ui/material_ui.dart';

class KanjiInfoColumn extends StatelessWidget {
  const KanjiInfoColumn({super.key, this.kanji});

  final Kanji? kanji;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Kanji>(
      stream: KanjiBloc.instance.kanji,
      builder: (_, AsyncSnapshot<Kanji> snapshot) {
        if (snapshot.hasData || kanji != null) {
          final Kanji kanji = this.kanji ?? snapshot.data!;

          Widget radicalPanel = const SizedBox.shrink();

          if (kanji.radicals.isNotEmpty) {
            radicalPanel = InkWell(
              splashColor: Theme.of(context).primaryColor,
              highlightColor: Theme.of(context).primaryColor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => SearchResultPage(radicals: kanji.radicals),
                  ),
                );
              },
              child: Column(
                children: <Widget>[
                  LabelDivider(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: 'ぶしゅ\n',
                            style: TextStyle(fontSize: 9, color: Colors.white),
                          ),
                          TextSpan(
                            text: '部首',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Text(
                      kanji.radicals,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Text(
                      kanji.radicalsMeaning,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                children: <Widget>[
                  if (kanji.jlpt != 0)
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
                  GradeChip(grade: kanji.grade),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: Text(
                  '${kanji.strokes} strokes',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (kanji.radicals.isNotEmpty)
                DescribedFeatureOverlay(
                  featureId: 'more_radicals',
                  // Unique id that identifies this overlay.
                  tapTarget: const Text('部首', style: TextStyle(fontSize: 18)),
                  // The widget that will be displayed as the tap target.
                  title: const Text('Radicals'),
                  description: const Text(
                    'Tap here if you want to see more kanji with this radical.',
                  ),
                  backgroundColor: Theme.of(context).primaryColor,
                  child: radicalPanel,
                ),
            ],
          );
        } else {
          return Container();
        }
      },
    );
  }
}
