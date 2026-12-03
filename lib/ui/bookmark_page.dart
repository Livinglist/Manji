import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/components/kanji_grid_view.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_view.dart';
import 'package:material_ui/material_ui.dart';

class MyKanjiPage extends StatefulWidget {
  const MyKanjiPage({super.key});

  @override
  State<MyKanjiPage> createState() => MyKanjiPageState();
}

class MyKanjiPageState extends State<MyKanjiPage> {
  //show gridview by default
  bool showGrid = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        appBar: AppBar(
          //title: Text('収蔵した漢字'),
          title: FuriganaText(
            text: '収蔵した漢字',
            tokens: <Token>[
              Token(text: '収蔵', furigana: 'しゅうぞう'),
              Token(text: '漢字', furigana: 'かんじ'),
            ],
            style: const TextStyle(fontSize: 20),
          ),
          actions: <Widget>[
            AnimatedCrossFade(
              firstChild: IconButton(
                icon: const Icon(Icons.view_headline, color: Colors.white),
                onPressed: () {
                  setState(() {
                    showGrid = !showGrid;
                  });
                },
              ),
              secondChild: IconButton(
                icon: const Icon(Icons.view_comfy, color: Colors.white),
                onPressed: () {
                  setState(() {
                    showGrid = !showGrid;
                  });
                },
              ),
              crossFadeState: showGrid
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: const Duration(milliseconds: 200),
            ),
          ],
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(
                icon: Icon(FontAwesomeIcons.solidBookmark, color: Colors.teal),
              ),
              Tab(icon: Icon(FontAwesomeIcons.bookHeart, color: Colors.red)),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            StreamBuilder<List<Kanji>>(
              stream: KanjiBloc.instance.allStarKanjis,
              builder: (BuildContext _, AsyncSnapshot<List<Kanji>> snapshot) {
                if (snapshot.hasData) {
                  final List<Kanji> kanjis = snapshot.data!;

                  if (kanjis.isEmpty) {
                    return SizedBox(
                      height: 200,
                      width: MediaQuery.of(context).size.width,
                      child: const Center(
                        child: Text(
                          'Go and explore more kanji！ (╯°Д°）╯',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    );
                  }

                  if (showGrid) return KanjiGridView(kanjis: kanjis);
                  return KanjiListView(kanjis: kanjis);
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
            StreamBuilder<List<Kanji>>(
              stream: KanjiBloc.instance.allFavKanjis,
              builder: (BuildContext _, AsyncSnapshot<List<Kanji>> snapshot) {
                if (snapshot.hasData) {
                  final List<Kanji> kanjis = snapshot.data!;

                  if (kanjis.isEmpty) {
                    return SizedBox(
                      height: 200,
                      width: MediaQuery.of(context).size.width,
                      child: const Center(
                        child: Text(
                          'Go and explore more kanji！ (╯°Д°）╯',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    );
                  }

                  if (showGrid) return KanjiGridView(kanjis: kanjis);
                  return KanjiListView(kanjis: kanjis);
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
