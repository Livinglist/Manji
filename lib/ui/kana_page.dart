import 'package:flutter_tts/flutter_tts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/kana_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:material_ui/material_ui.dart';

class KanaPage extends StatefulWidget {
  const KanaPage({super.key});

  @override
  State<KanaPage> createState() => KanaPageState();
}

class KanaPageState extends State<KanaPage> {
  final FlutterTts flutterTts = FlutterTts();
  bool showHandwritten = true;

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

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        appBar: AppBar(
          title: FuriganaText(
            text: '仮名',
            tokens: <Token>[Token(text: '仮名', furigana: 'かな')],
            style: const TextStyle(fontSize: 20),
          ),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'ひらがな'),
              Tab(text: 'カタカナ'),
            ],
          ),
          actions: <Widget>[
            IconButton(
              icon: Icon(
                showHandwritten
                    ? FontAwesomeIcons.book
                    : FontAwesomeIcons.signature,
              ),
              onPressed: () =>
                  setState(() => showHandwritten = !showHandwritten),
            ),
          ],
        ),
        body: TabBarView(
          children: <Widget>[
            StreamBuilder<List<Hiragana>>(
              stream: kanaBloc.hiragana,
              builder:
                  (BuildContext _, AsyncSnapshot<List<Hiragana>> snapshot) {
                    if (snapshot.hasData) {
                      final List<Hiragana> hiraganas = snapshot.data!;
                      return KanaGridView(
                        kanas: hiraganas,
                        showHandwritten: showHandwritten,
                        onTap: flutterTts.speak,
                      );
                    } else {
                      return const Center(child: CircularProgressIndicator());
                    }
                  },
            ),
            StreamBuilder<List<Katakana>>(
              stream: kanaBloc.katakana,
              builder:
                  (BuildContext _, AsyncSnapshot<List<Katakana>> snapshot) {
                    if (snapshot.hasData) {
                      final List<Katakana> katakana = snapshot.data!;
                      return KanaGridView(
                        kanas: katakana,
                        showHandwritten: showHandwritten,
                        onTap: flutterTts.speak,
                      );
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

class KanaGridView extends StatelessWidget {
  const KanaGridView({
    required this.kanas,
    required this.showHandwritten,
    required this.onTap,
    super.key,
  });

  final List<Kana> kanas;
  final bool showHandwritten;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 5,
        children: List<Widget>.generate(kanas.length, (int index) {
          return Center(
            child: InkWell(
              onTap: () => onTap(kanas[index].kana),
              child: showHandwritten
                  ? SizedBox(
                      width: MediaQuery.of(context).size.width / 5,
                      height: MediaQuery.of(context).size.width / 5,
                      child: Center(
                        child: Stack(
                          children: <Widget>[
                            Align(
                              child: Text(
                                kanas[index].kana,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontFamily: 'Ai',
                                ),
                                textScaler: TextScaler.linear(
                                  MediaQuery.of(context).size.width / 375,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                kanas[index].pron,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                                textScaler: TextScaler.linear(
                                  MediaQuery.of(context).size.width / 375,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SizedBox(
                      width: MediaQuery.of(context).size.width / 5,
                      height: MediaQuery.of(context).size.width / 5,
                      child: Center(
                        child: Stack(
                          children: <Widget>[
                            Align(
                              child: Text(
                                kanas[index].kana,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                ),
                                textScaler: TextScaler.linear(
                                  MediaQuery.of(context).size.width / 375,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                kanas[index].pron,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                                textScaler: TextScaler.linear(
                                  MediaQuery.of(context).size.width / 375,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          );
        }),
      ),
    );
  }
}
