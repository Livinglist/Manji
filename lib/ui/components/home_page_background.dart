import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:kanji_dictionary/resource/constants.dart';
import 'package:kanji_dictionary/utils/device.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vibration/vibration.dart';

typedef KanjiCallback = void Function(String);

class HomePageBackground extends StatefulWidget {
  const HomePageBackground({
    super.key,
    this.callback,
    this.animationController,
  });

  final KanjiCallback? callback;
  final AnimationController? animationController;

  @override
  HomePageBackgroundState createState() => HomePageBackgroundState();
}

class HomePageBackgroundState extends State<HomePageBackground> {
  final int totalKanji = Device.get().isTablet ? 500 : 190;
  final int total = Device.get().isTablet ? 500 : 190;
  int perRow = Device.get().isTablet ? 20 : 10;
  double width = 0;
  double height = 0;
  late List<GlobalKey<State<StatefulWidget>>> keys;
  List<String> kanji = <String>['', '', ''];
  GlobalKey<State<StatefulWidget>>? targetKey;
  late List<Map<String, Object?>> kanjiJsons;
  bool initialized = false;
  bool visible = false;
  bool shouldVibrate = false;

  @override
  void initState() {
    super.initState();
    keys = List<GlobalKey<State<StatefulWidget>>>.generate(
      totalKanji,
      (int _) => GlobalKey<State<StatefulWidget>>(),
    );

    Vibration.hasCustomVibrationsSupport().then((bool hasCoreHaptics) {
      setState(() {
        shouldVibrate = hasCoreHaptics;
      });
    });
  }

  void setTarget(Offset ptrPos) {
    for (int i = 0; i < keys.length; i++) {
      final BuildContext? cxt = keys[i].currentContext;
      if (cxt != null) {
        final RenderBox rBox = cxt.findRenderObject()! as RenderBox;
        final Offset pos = rBox.localToGlobal(Offset.zero);

        if (ptrPos.dy >= pos.dy &&
            ptrPos.dy <= pos.dy + cxt.size!.height &&
            ptrPos.dx >= pos.dx &&
            ptrPos.dx <= pos.dx + (width / perRow)) {
          setState(() {
            if (targetKey != keys[i] && shouldVibrate) {
              Vibration.cancel().then((_) {
                Vibration.vibrate(
                  pattern: <int>[0, 5],
                  intensities: <int>[255],
                );
              });
            }

            targetKey = keys[i];
            final Map<String, Object?> entry = kanjiJsons[i];
            final Map<String, Object?> onyomi =
                entry['onyomi']! as Map<String, Object?>;
            final Map<String, Object?> kunyomi =
                entry['kunyomi']! as Map<String, Object?>;
            final Map<String, Object?> meaning =
                entry['meaning']! as Map<String, Object?>;
            final String character = entry['character']! as String;
            final String hiragana = kunyomi['hiragana'].toString().replaceAll(
              'n/a',
              '',
            );
            kanji = <String>[
              character,
              '${onyomi['katakana']} $hiragana',
              meaning['english'].toString(),
            ];
            widget.callback?.call(character);
            visible = true;
          });
          break;
        }
      }
    }
  }

  Future<void> fetch() async {
    if (!initialized) {
      final String res = await rootBundle
          .loadString('data/data')
          .whenComplete(() => initialized = true);
      kanjiJsons =
          (json.decode(res) as List<Object?>)
              .map(
                (Object? value) =>
                    (value! as Map<String, Object?>)['kanji']!
                        as Map<String, Object?>,
              )
              .toList()
            ..shuffle();
      kanjiJsons = kanjiJsons.take(totalKanji).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    perRow = Device.get().isTablet ? (width < 505 ? 10 : 20) : 10;

    return Container(
      decoration: Theme.of(context).primaryColor == Colors.black
          ? const BoxDecoration(color: Colors.black)
          : BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const <double>[0.1, 0.5, 0.7, 1],
                colors: <Color>[
                  Theme.of(context).primaryColor,
                  Colors.grey[600]!,
                  Colors.grey[500]!,
                  Colors.grey[400]!,
                ],
              ),
            ),
      child: Scaffold(
        //backgroundColor: Theme.of(context).primaryColor,
        backgroundColor: Colors.transparent,
        body: GestureDetector(
          onPanDown: (DragDownDetails dtl) => setTarget(dtl.globalPosition),
          onPanStart: (DragStartDetails dtl) => setTarget(dtl.globalPosition),
          onPanUpdate: (DragUpdateDetails dtl) => setTarget(dtl.globalPosition),
          onPanEnd: (_) => setState(() {
            targetKey = null;
            visible = false;
          }),
          onPanCancel: () => setState(() {
            targetKey = null;
            visible = true;
          }),
          child: FutureBuilder<void>(
            future: fetch(),
            builder: (_, AsyncSnapshot<void> snap) {
              if (initialized) {
                return SizedBox(
                  height: double.infinity,
                  child: GridView(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: perRow,
                    ),
                    children: buildChildren(),
                  ),
                );
              } else {
                return Container();
              }
              //return Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }

  List<Widget> buildChildren() {
    return List<Widget>.generate(total, (int i) {
      return AnimatedOpacity(
        opacity: keys[i] == targetKey ? 1 : 0.2,
        duration: const Duration(milliseconds: 300),
        key: keys[i],
        child: Center(
          child: Text(
            kanjiJsons[i]['character']! as String,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontFamily: Fonts.kazei,
            ),
          ),
        ),
      );
    });
  }
}
