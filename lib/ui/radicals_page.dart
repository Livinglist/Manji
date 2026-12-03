import 'package:kanji_dictionary/models/kanji.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vibration/vibration.dart';

class RadicalsPage extends StatefulWidget {
  const RadicalsPage({required this.selectedRadicals, super.key});

  final List<String> selectedRadicals;

  @override
  _RadicalsPageState createState() => _RadicalsPageState();
}

class _RadicalsPageState extends State<RadicalsPage> {
  final ScrollController scrollController = ScrollController();
  final Map<String, bool> radicalsMap = <String, bool>{};
  bool showShadow = false;
  bool shouldVibrate = false;
  bool showMeanings = false;

  @override
  void initState() {
    radicalsMap.addAll(
      radicalsToMeaning.map(
        (String key, String value) => MapEntry<String, bool>(key, false),
      ),
    );

    for (final String selected in widget.selectedRadicals) {
      radicalsMap[selected] = true;
    }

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

    Vibration.hasCustomVibrationsSupport().then((bool hasCoreHaptics) {
      setState(() {
        shouldVibrate = hasCoreHaptics;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Map<String, bool>>(
      canPop: false,
      child: Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(radicalsMap),
          ),
          title: const Text('Radicals'),
          elevation: showShadow ? 8 : 0,
        ),
        body: ListView(
          controller: scrollController,
          shrinkWrap: true,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 4),
              child: Row(
                children: <Widget>[
                  ActionChip(
                    label: const Text(
                      'Clear',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Colors.orange,
                    onPressed: () {
                      setState(() {
                        radicalsMap.updateAll(
                          (String key, bool value) => false,
                        );
                      });

                      if (shouldVibrate) {
                        Vibration.cancel().then((_) {
                          Vibration.vibrate(
                            pattern: <int>[0, 5],
                            intensities: <int>[200],
                          );
                        });
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: Text(
                      showMeanings ? 'Hide meanings' : 'Show meanings',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Colors.orange,
                    onPressed: () {
                      setState(() {
                        showMeanings = !showMeanings;
                      });

                      if (shouldVibrate) {
                        Vibration.cancel().then((_) {
                          Vibration.vibrate(
                            pattern: <int>[0, 5],
                            intensities: <int>[200],
                          );
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Divider(height: 0),
            ),
            ...buildChildren(),
          ],
        ),
      ),
    );
  }

  List<Widget> buildChildren() {
    final List<Widget> children = <Widget>[];
    final Color dividerColor = Theme.of(context).primaryColor == Colors.black
        ? Colors.white38
        : Colors.black12;

    for (final int stroke in strokesToRadicals.keys.toList()..sort()) {
      String strokeText = '$stroke strokes';

      if (stroke == 1) {
        strokeText = strokeText.substring(0, strokeText.length - 1);
      }

      final Padding wrap = Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 4),
        child: Wrap(
          spacing: 8,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Container(
                key: ObjectKey(strokeText),
                height: 32,
                width: 96,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: const BorderRadius.all(Radius.circular(18)),
                ),
                child: Center(
                  child: Text(
                    strokeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            for (final String r in strokesToRadicals[stroke]!)
              FilterChip(
                key: ObjectKey(r),
                selected: radicalsMap[r]!,
                elevation: radicalsMap[r]! ? 4 : 0,
                label: Text(
                  showMeanings ? "$r${" | ${radicalsToMeaning[r]}"}" : r,
                ),
                onSelected: (bool val) {
                  setState(() {
                    radicalsMap[r] = !radicalsMap[r]!;
                  });

                  if (shouldVibrate) {
                    Vibration.cancel().then((_) {
                      Vibration.vibrate(
                        pattern: <int>[0, 5],
                        intensities: <int>[200],
                      );
                    });
                  }
                },
              ),
          ],
        ),
      );

      children
        ..add(wrap)
        ..add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Divider(height: 0, color: dividerColor),
          ),
        );
    }

    children
      ..removeLast()
      ..add(const SizedBox(height: 128));

    return children;
  }
}
