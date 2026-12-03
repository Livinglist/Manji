import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:feature_discovery/feature_discovery.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:kanji_dictionary/bloc/kana_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/bloc/search_bloc.dart';
import 'package:kanji_dictionary/bloc/siri_suggestion_bloc.dart';
import 'package:kanji_dictionary/ui/bookmark_page.dart';
import 'package:kanji_dictionary/ui/components/compact_kanji_list_tile.dart';
import 'package:kanji_dictionary/ui/components/daily_kanji_card.dart';
import 'package:kanji_dictionary/ui/components/home_page_background.dart';
import 'package:kanji_dictionary/ui/custom_list_page.dart';
import 'package:kanji_dictionary/ui/education_kanji_page.dart';
import 'package:kanji_dictionary/ui/jlpt_kanji_page.dart';
import 'package:kanji_dictionary/ui/kana_page.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:kanji_dictionary/ui/kanji_recognize_page/kanji_recognize_page.dart';
import 'package:kanji_dictionary/ui/progress_pages/progress_page.dart';
import 'package:kanji_dictionary/ui/quiz_pages/quiz_page.dart';
import 'package:kanji_dictionary/ui/search_result_page.dart';
import 'package:kanji_dictionary/ui/settings_page.dart';
import 'package:kanji_dictionary/ui/text_recognize_page/text_recognize_page.dart';
import 'package:kanji_dictionary/utils/device.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final TextEditingController textEditingController = TextEditingController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<HomePageBackgroundState> backgroundKey =
      GlobalKey<HomePageBackgroundState>();
  final FocusNode focusNode = FocusNode();
  final SearchBloc searchBloc = SearchBloc();
  double mainPageScale = 1;
  double opacity = 0;
  late final AnimationController animationController;
  Tween<double> tween = Tween<double>(begin: 0, end: 1);
  bool isEntering = false;
  Timer? _introTimer;
  late final StreamSubscription<String?> _siriSubscription;

  @override
  void initState() {
    kanaBloc.init();
    KanjiListBloc.instance.init();
    animationController = AnimationController(
      vsync: this,
      value: 1,
      duration: const Duration(seconds: 1),
    );

    SchedulerBinding.instance.addPostFrameCallback((Duration duration) {
      FeatureDiscovery.discoverFeatures(context, const <String>{
        'kanji_recognition',
        'kanji_extraction',
      });
    });

    super.initState();

    _introTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        opacity = 1;
      });
    });

    _siriSubscription = SiriSuggestionBloc.instance.siriSuggestion.listen((
      String? kanjiStr,
    ) {
      if (mounted && kanjiStr != null) {
        final Kanji? kanji = KanjiBloc.instance.allKanjisMap[kanjiStr];
        if (kanji == null) return;
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (BuildContext _) => KanjiDetailPage(kanji: kanji),
          ),
        );
      }
    });

    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        setState(() {
          isEntering = true;
        });
      } else {
        setState(() {
          isEntering = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _introTimer?.cancel();
    unawaited(_siriSubscription.cancel());
    animationController.dispose();
    textEditingController.dispose();
    focusNode.dispose();
    searchBloc.dispose();
    super.dispose();
  }

  Future<ImageSource?> getImageSource() {
    return showCupertinoModalPopup<ImageSource>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        message: const Text('Choose an image to detect kanji from'),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        actions: <Widget>[
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: const Text('Camera', style: TextStyle(color: Colors.blue)),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: const Text('Gallery', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final TextStyle subtitleStyle = TextStyle(
      color: Theme.of(context).primaryColor == Colors.black
          ? Colors.white60
          : Colors.black54,
    );

    return Scaffold(
      drawerEdgeDragWidth: 50,
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        actions: <Widget>[
          DescribedFeatureOverlay(
            featureId: 'kanji_recognition',
            // Unique id that identifies this overlay.
            tapTarget: IconButton(
              onPressed: null,
              icon: Transform.translate(
                offset: const Offset(0, -1.5),
                child: const Icon(FontAwesomeIcons.edit, size: 20),
              ),
            ),
            // The widget that will be displayed as the tap target.
            title: const Text('Write it down'),
            description: const Text(
              'Write down the kanji and Manji will tell you what kanji it is.',
            ),
            backgroundColor: Theme.of(context).primaryColor,
            child: IconButton(
              icon: Transform.translate(
                offset: const Offset(0, -1.5),
                child: const Icon(FontAwesomeIcons.edit, size: 20),
              ),
              onPressed: () {
                focusNode.unfocus();
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => const KanjiRecognizePage(),
                  ),
                );
              },
            ),
          ),
          DescribedFeatureOverlay(
            featureId: 'kanji_extraction',
            // Unique id that identifies this overlay.
            tapTarget: IconButton(
              onPressed: null,
              icon: Transform.rotate(
                angle: pi / 2,
                child: const Icon(Icons.flip),
              ),
            ),
            title: const Text('Look it up'),
            description: const Text(
              'Upload an image and all the kanji on it will be extracted.',
            ),
            backgroundColor: Theme.of(context).primaryColor,
            child: IconButton(
              icon: Transform.rotate(
                angle: pi / 2,
                child: const Icon(Icons.flip),
              ),
              onPressed: () async {
                focusNode.unfocus();
                final List<ConnectivityResult> connectivity =
                    await Connectivity().checkConnectivity();
                if (!context.mounted) return;
                if (connectivity.contains(ConnectivityResult.none)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Text Recognition requires access to Internet',
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.red,
                      action: SnackBarAction(
                        label: 'Dismiss',
                        onPressed: () =>
                            ScaffoldMessenger.of(context).hideCurrentSnackBar(),
                      ),
                    ),
                  );
                  return;
                }
                final ImageSource? source = await getImageSource();
                if (!context.mounted || source == null) return;
                await Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) =>
                        TextRecognizePage(imageSource: source),
                  ),
                );
              },
            ),
          ),
        ],
        title: const Text('Manji'),
        elevation: 0,
      ),
      drawer: DrawerListener(
        onPositionChange: (FractionalOffset offset) {
          if (Device.get().isTablet == false) {
            animationController.value = offset.dx;
          }
        },
        child: Drawer(
          child: Material(
            color: Theme.of(context).primaryColor == Colors.black
                ? Colors.black
                : Colors.grey[600],
            child: Column(
              children: <Widget>[
                const SizedBox(height: 50),
                ListTile(
                  title: const Text(
                    '仮名',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Kana', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const KanaPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    '日本語能力試験漢字',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('JLPT Kanji', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const JLPTKanjiPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    '教育漢字',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Kyōiku Kanji', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const EducationKanjiPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    '収蔵した漢字',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Favorite Kanji', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const MyKanjiPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    '漢字リスト',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Kanji Lists', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const MyListPage(),
                      ),
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(color: Colors.white60, height: 0),
                ),
                ListTile(
                  title: const Text(
                    '進度',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Progress', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const ProgressPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    'クイズ',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Quiz', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const QuizPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    '設定',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text('Settings', style: subtitleStyle),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) => const SettingsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: AnimatedBuilder(
                animation: animationController,
                builder: (BuildContext _, Widget? __) {
                  return HomePageBackground(
                    key: backgroundKey,
                    animationController: animationController,
                    callback: (String kanji) {
                      if (textEditingController.text.isEmpty ||
                          textEditingController.text.length == 1) {
                        focusNode.unfocus();
                        textEditingController.text = kanji;
                      }
                    },
                  );
                },
              ),
            ),
            Positioned(
              top: 80,
              left: Device.get().isTablet ? (width < 505 ? 22 : 256) : 22,
              right: Device.get().isTablet ? (width < 505 ? 22 : 256) : 22,
              child: Center(
                child: Container(
                  decoration: const BoxDecoration(
                    boxShadow: <BoxShadow>[
                      BoxShadow(color: Colors.black54, blurRadius: 8),
                    ],
                    color: Colors.white,
                  ),
                  height: 42,
                  //width: MediaQuery.of(context).size.width * 0.9,
                  child: const Flex(
                    direction: Axis.horizontal,
                    mainAxisAlignment: MainAxisAlignment.center,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 160,
              left: Device.get().isTablet ? (width < 505 ? 22 : 256) : 22,
              right: Device.get().isTablet ? (width < 505 ? 22 : 256) : 22,
              child: AnimatedBuilder(
                animation: animationController,
                child: const DailyKanjiCard(),
                builder: (BuildContext _, Widget? child) {
                  return Opacity(
                    opacity: tween.animate(animationController).value,
                    child: child,
                  );
                },
              ),
            ),
            Positioned(
              top: 122,
              left: Device.get().isTablet ? (width < 505 ? 22 : 256) : 22,
              right: Device.get().isTablet ? (width < 505 ? 22 : 256) : 22,
              child: Center(
                child: StreamBuilder<List<Kanji>>(
                  stream: searchBloc.results,
                  builder:
                      (BuildContext _, AsyncSnapshot<List<Kanji>> snapshot) {
                        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                          final List<Kanji> kanjis = snapshot.data!;
                          return Container(
                            decoration: BoxDecoration(
                              boxShadow: const <BoxShadow>[
                                BoxShadow(color: Colors.black54, blurRadius: 8),
                              ],
                              color: Theme.of(context).primaryColor,
                            ),
                            height: 480,
                            //width: MediaQuery.of(context).size.width * 0.9,
                            child: ListView(
                              children: kanjis
                                  .map(
                                    (Kanji e) => Material(
                                      color: Theme.of(context).primaryColor,
                                      child: CompactKanjiListTile(kanji: e),
                                    ),
                                  )
                                  .toList(),
                            ),
                          );
                        } else {
                          return Container();
                        }
                      },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onSearchPressed() {
    final String text = textEditingController.text;
    if (text.length == 1 && KanjiBloc.instance.allKanjisMap.containsKey(text)) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext _) =>
              KanjiDetailPage(kanjiStr: textEditingController.text),
        ),
      ).then((void value) {
        searchBloc.clear();
      });
    } else {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (BuildContext _) => SearchResultPage(text: text),
        ),
      );
    }
  }

  bool areAllKanjis(String text) {
    for (int i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) > 12543) {
        continue;
      } else {
        return false;
      }
    }
    return true;
  }
}

class DrawerListener extends StatefulWidget {
  const DrawerListener({required this.child, this.onPositionChange, super.key});

  final Widget child;
  final ValueChanged<FractionalOffset>? onPositionChange;

  @override
  _DrawerListenerState createState() => _DrawerListenerState();
}

class _DrawerListenerState extends State<DrawerListener> {
  final GlobalKey _drawerKey = GlobalKey();
  late int taskID;
  Offset? currentOffset;

  @override
  void initState() {
    super.initState();
    _postTask();
  }

  void _postTask() {
    taskID = SchedulerBinding.instance.scheduleFrameCallback((_) {
      if (widget.onPositionChange != null) {
        final RenderBox? box =
            _drawerKey.currentContext?.findRenderObject() as RenderBox?;
        if (box != null) {
          final Offset newOffset = box.globalToLocal(Offset.zero);
          if (newOffset != currentOffset) {
            currentOffset = newOffset;
            widget.onPositionChange!(
              FractionalOffset.fromOffsetAndRect(
                newOffset,
                Rect.fromLTRB(0, 0, box.size.width, box.size.height),
              ),
            );
          }
        }
      }

      _postTask();
    });
  }

  @override
  void dispose() {
    SchedulerBinding.instance.cancelFrameCallbackWithId(taskID);
    widget.onPositionChange?.call(FractionalOffset.topRight);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(key: _drawerKey, child: widget.child);
  }
}
