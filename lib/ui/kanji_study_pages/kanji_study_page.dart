import 'dart:math';

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/kanji_study_pages/components/kanji_card.dart';
import 'package:kanji_dictionary/ui/kanji_study_pages/kanji_study_help_page.dart';
import 'package:material_ui/material_ui.dart';

class KanjiStudyPage extends StatefulWidget {
  KanjiStudyPage({super.key, required List<Kanji> kanjis})
    : kanjis = List<Kanji>.from(kanjis);

  final List<Kanji> kanjis;

  @override
  _KanjiStudyPageState createState() => _KanjiStudyPageState();
}

class _KanjiStudyPageState extends State<KanjiStudyPage>
    with SingleTickerProviderStateMixin {
  final PageController pageController = PageController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final Tween<double> angleTween = Tween<double>(begin: 0, end: pi / 8);

  late AnimationController animationController;
  GlobalKey<KanjiCardState> mainCardKey = GlobalKey<KanjiCardState>();
  List<KanjiCardContent> contents = <KanjiCardContent>[];
  late Widget mainCard;
  int index = 0;
  double initialDx = 0;
  double distance = 0;

  ///The progress indicating how many cards out of all have been viewed.
  double cardsProgress = 0;

  ///The progress indicating how many cards out of all have been memorized.
  double studyProgress = 0;

  late int cardsCount;

  static const List<String> celebrateString = <String>[
    'You are the chosen one.',
    'お前はもう死んでいる!',
    "Dannnnng, ain't nobody told me you this good.",
    'Good',
    'Perfecto',
    'You are one step away from being the King of Kanji. ( ͡° ͜ʖ ͡°)',
    'WOW',
    '( ✧≖ ͜ʖ≖)',
    '(ó﹏ò｡)',
    'ヽ(ﾟДﾟ)ﾉ',
    '(ง ͡ʘ ͜ʖ ͡ʘ)ง',
    '(☞ ͡° ͜ʖ ͡°)☞',
    'ᕕ( ͡° ͜ʖ ͡°)ᕗ',
    '( ✧≖ ͜ʖ≖)',
    '( ͡~ ͜ʖ ͡°)',
    '♡(ŐωŐ人)',
    '( ͡°( ͡° ͜ʖ( ͡° ͜ʖ ͡°)ʖ ͡°) ͡°)',
    '(ᗒᗣᗕ)՞ STOP IT',
    'ಥ_ಥ, Can I have at least a five star review',
    '(╬ಠ益ಠ)',
    'ᕙ(▀̿̿Ĺ̯̿̿▀̿ ̿) ᕗ',
    '(╯ ͠° ͟ʖ ͡°)╯┻━┻ Why are you so good',
    '•́ε•̀٥',
    '( ͡ʘ ͜ʖ ͡ʘ) すごい！',
    'すごい...君の名前は？',
    '这么牛逼的吗',
    '666',
  ];

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      lowerBound: -1,
      upperBound: 1,
    );
    animationController.value = 0;

    for (final Kanji kanji in widget.kanjis) {
      for (final ContentType type in ContentType.values) {
        final KanjiCardContent content = KanjiCardContent(
          kanji: kanji,
          contentType: type,
        );
        contents.add(content);
      }
    }

    cardsCount = contents.length;
    contents.shuffle(Random(DateTime.now().millisecondsSinceEpoch));

    mainCard = GestureDetector(
      child: KanjiCard(kanjiCardContent: contents.first, key: mainCardKey),
    );
  }

  @override
  void dispose() {
    animationController.dispose();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor == Colors.black
          ? Colors.black
          : Theme.of(context).primaryColor,
      appBar: AppBar(
        title: const Text(''),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: Text(
                '$index/$cardsCount',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              FontAwesomeIcons.solidQuestion,
              color: Colors.white,
              size: 18,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const KanjiStudyHelpPage(),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0),
          child: Stack(
            children: <Widget>[
              LinearProgressIndicator(
                value: cardsProgress,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.blueGrey,
                ),
                backgroundColor: Colors.grey,
              ),
              LinearProgressIndicator(
                value: studyProgress,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[800]!),
                backgroundColor: Colors.transparent,
              ),
            ],
          ),
        ),
      ),
      body: Listener(
        onPointerDown: (PointerDownEvent downEvent) {
          setState(() {
            initialDx = downEvent.position.dx;
            distance = MediaQuery.of(context).size.width - initialDx;
          });
        },
        onPointerMove: (PointerMoveEvent moveEvent) {
          if (moveEvent.position.dx - initialDx < 0) {
            animationController.value =
                (moveEvent.position.dx - initialDx) / initialDx;
          } else {
            animationController.value =
                (moveEvent.position.dx - initialDx) / distance;
          }
        },
        onPointerUp: (PointerUpEvent _) {
          animationController.value = 0;
        },
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              ...buildMockCards(),
              if (contents.isNotEmpty)
                Positioned(
                  top: 80,
                  child: Draggable<KanjiCardContent>(
                    data: contents[0],
                    childWhenDragging: Container(),
                    feedback: AnimatedBuilder(
                      animation: animationController,
                      builder: (_, __) {
                        return Transform.rotate(
                          angle: animationController.drive(angleTween).value,
                          child: mainCard,
                        );
                      },
                    ),
                    onDragEnd: (DraggableDetails dragDetails) {
                      //Swipe right.
                      if (dragDetails.offset.dx > 230 ||
                          dragDetails.velocity.pixelsPerSecond.dx > 1600) {
                        setState(() {
                          contents.add(contents[0]);
                          contents.removeAt(0);
                          mainCardKey = GlobalKey<KanjiCardState>();
                          mainCard = GestureDetector(
                            child: KanjiCard(
                              kanjiCardContent: contents.first,
                              key: mainCardKey,
                            ),
                          );
                          cardsProgress = cardsProgress == 1
                              ? 1
                              : cardsProgress + 1.0 / cardsCount;
                        });

                        //Swipe left.
                      } else if (dragDetails.offset.dx < -170 ||
                          dragDetails.velocity.pixelsPerSecond.dx < -1600) {
                        setState(() {
                          index++;
                          contents.removeAt(0);
                          mainCardKey = GlobalKey<KanjiCardState>();
                          if (contents.isEmpty) {
                            mainCard = Container();
                            final int timeStamp =
                                DateTime.now().millisecondsSinceEpoch;
                            for (final Kanji i in widget.kanjis) {
                              i.timeStamps.add(timeStamp);
                            }
                            KanjiBloc.instance.updateTimeStampsForKanjis(
                              widget.kanjis,
                            );
                          } else {
                            mainCard = GestureDetector(
                              child: KanjiCard(
                                kanjiCardContent: contents.first,
                                key: mainCardKey,
                              ),
                            );
                          }

                          studyProgress = studyProgress == 1
                              ? 1
                              : studyProgress + 1.0 / cardsCount;
                        });
                      }
                    },
                    child: mainCard,
                  ),
                ),
              if (contents.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    celebrateString.elementAt(
                      Random(DateTime.now().millisecondsSinceEpoch)
                          .nextInt(celebrateString.length),
                    ),
                    style: TextStyle(
                      color: Theme.of(context).primaryColor == Colors.black
                          ? Colors.white60
                          : Colors.black54,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> buildMockCards() {
    final List<Widget> children = <Widget>[];
    if (contents.length > 1) {
      for (int i = min(contents.length - 1, 10); i >= 1; i--) {
        children.add(
          AnimatedBuilder(
            animation: animationController,
            child: KanjiCard(
              color: Colors.grey[700]!.withAlpha(
                200 + ((55 / 10) * (10 - i)).toInt(),
              ),
              kanjiCardContent: contents.elementAt(i),
            ),
            builder: (_, Widget? child) {
              final double beginTop = 80 - i * 15.0 + i * i;
              final double endTop = 80 - (i - 1) * 15.0 + (i - 1) * (i - 1);
              final double beginScale = 0.6 + (0.4 / 10) * (10 - i);
              final double endScale = 0.6 + (0.4 / 10) * (10 - i + 1);
              final double top =
                  beginTop +
                  animationController.value.abs() * (endTop - beginTop).abs();
              final double scale =
                  beginScale +
                  animationController.value.abs() *
                      (endScale - beginScale).abs();

              return Positioned(
                top: top,
                child: Transform.scale(
                  alignment: Alignment.topCenter,
                  scale: scale,
                  child: child,
                ),
              );
            },
          ),
        );
      }
    }

    return children;
  }
}
