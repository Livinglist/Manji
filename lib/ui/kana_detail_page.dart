import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/components/kanji_grid_view.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_view.dart';
import 'package:material_ui/material_ui.dart';

class KanaDetailPage extends StatefulWidget {
  const KanaDetailPage(this.kana, this.yomikata, {super.key});

  final String kana;
  final Yomikata yomikata;

  @override
  State<KanaDetailPage> createState() => KanaDetailPageState();
}

class KanaDetailPageState extends State<KanaDetailPage> {
  final FlutterTts flutterTts = FlutterTts();
  List<Kanji> kanjis = <Kanji>[];
  bool showGrid = false;
  late final StreamSubscription<Kanji> _kanjiSubscription;
  bool showShadow = false;
  ScrollController gridScrollController = ScrollController();
  ScrollController listScrollController = ScrollController();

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

    _kanjiSubscription = KanjiBloc.instance
        .findKanjiByKana(widget.kana, widget.yomikata)
        .listen((Kanji kanji) {
          if (!mounted) return;
          setState(() {
            kanjis.add(kanji);
          });
        });

    gridScrollController.addListener(() {
      if (mounted) {
        if (gridScrollController.offset <= 0) {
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

    listScrollController.addListener(() {
      if (mounted) {
        if (listScrollController.offset <= 0) {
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

    super.initState();
  }

  @override
  void dispose() {
    unawaited(_kanjiSubscription.cancel());
    unawaited(flutterTts.stop());
    listScrollController.dispose();
    gridScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: 0,
        title: Container(),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => flutterTts.speak(widget.kana),
          ),
          IconButton(
            icon: AnimatedCrossFade(
              firstChild: const Icon(Icons.view_headline, color: Colors.white),
              secondChild: const Icon(Icons.view_comfy, color: Colors.white),
              crossFadeState: showGrid
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: const Duration(milliseconds: 200),
            ),
            onPressed: () {
              setState(() {
                showGrid = !showGrid;
              });
            },
          ),
        ],
      ),
      body: Flex(
        direction: Axis.vertical,
        children: <Widget>[
          Align(
            alignment: Alignment.topCenter,
            child: Material(
              color: Theme.of(context).primaryColor,
              elevation: showShadow ? 8 : 0,
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: 100,
                child: Center(
                  child: Text(
                    widget.kana,
                    style: const TextStyle(
                      fontSize: 48,
                      color: Colors.white,
                      //fontFamily: 'Ai'
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: showGrid
                ? KanjiGridView(
                    kanjis: kanjis,
                    scrollController: gridScrollController,
                  )
                : KanjiListView(
                    kanjis: kanjis,
                    scrollController: listScrollController,
                  ),
          ),
        ],
      ),
    );
  }
}
