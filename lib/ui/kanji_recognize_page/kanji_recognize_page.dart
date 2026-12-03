import 'dart:typed_data';

import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_recognition_bloc.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_tile.dart';
import 'package:kanji_dictionary/ui/kanji_recognize_page/resource/constants.dart';
import 'package:kanji_dictionary/utils/device.dart';
import 'package:material_ui/material_ui.dart';

class DrawingPainter extends CustomPainter {
  DrawingPainter({required this.offsetPoints});
  final List<Offset?> offsetPoints;

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < offsetPoints.length - 1; i++) {
      if (offsetPoints[i] != null && offsetPoints[i + 1] != null) {
        canvas.drawLine(offsetPoints[i]!, offsetPoints[i + 1]!, kDrawingPaint);
      }
    }
  }

  @override
  bool shouldRepaint(DrawingPainter oldDelegate) => true;
}

class KanjiRecognizePage extends StatefulWidget {
  const KanjiRecognizePage({super.key, this.title = ''});

  final String title;

  @override
  _KanjiRecognizePageState createState() => _KanjiRecognizePageState();
}

class _KanjiRecognizePageState extends State<KanjiRecognizePage>
    with SingleTickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  late AnimationController animationController;
  bool showShadow = false;
  bool canvasEnabled = true;
  List<Offset?> points = <Offset?>[];
  late Uint8List bytesData;

  void _cleanDrawing() {
    setState(() {
      points = <Offset?>[];
    });
  }

  @override
  void initState() {
    animationController = AnimationController(vsync: this, value: 1);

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

    scrollController.addListener(() {
      if (mounted) {
        scrollController.addListener(() {
          if (mounted) {
            animationController.value = scrollController.offset >= 120
                ? 0
                : 1 - scrollController.offset / 120;
          }
        });
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // debugPrint(MediaQuery.of(context).size.width -
    // MediaQuery.of(context).padding.top);
    return Scaffold(
      appBar: AppBar(
        elevation: showShadow ? 8 : 0,
        title: Text(widget.title),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: StreamBuilder<List<Kanji>>(
              stream: kanjiRecognizeBloc.predictedKanji,
              builder: (_, AsyncSnapshot<List<Kanji>> snapshot) {
                if (snapshot.hasData) {
                  final List<Kanji> kanjis = snapshot.data!;

                  return Center(child: Text('${kanjis.length} kanji found'));
                }
                return Container();
              },
            ),
          ),
        ],
      ),
      backgroundColor: Theme.of(context).primaryColor,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Device.get().isTablet
                ? buildTopForTablet()
                : buildTopForPhone(),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedBuilder(
              animation: animationController,
              child: Device.get().isTablet ? buildForTablet() : buildForPhone(),
              builder: (_, Widget? child) {
                return Opacity(
                  opacity: animationController.value,
                  child: animationController.value <= 0 ? Container() : child,
                );
              },
            ),
          ),
        ],
      ),
      //      body: Container(
      //          color: Colors.white,
      //          child: SingleChildScrollView(
      //            physics: NeverScrollableScrollPhysics(),
      //            child: Column(
      //              mainAxisAlignment: MainAxisAlignment.start,
      //              children: <Widget>[
      // Device.get().isTablet ? buildTopForTablet() :
      // buildTopForPhone(),
      // Device.get().isTablet ? buildForTablet() : buildForPhone(),
      //                Container(
      //                  height: 50,
      //                  color: Colors.white,
      //                )
      //              ],
      //            ),
      //          )),
      floatingActionButton: FloatingActionButton(
        onPressed: _cleanDrawing,
        tooltip: 'Clean',
        child: const Icon(Icons.delete),
      ),
    );
  }

  void _predictDrawing() {
    final double width = MediaQuery.of(context).size.width;
    final double canvasSize = Device.get().isTablet && width > 360
        ? 360
        : width;
    kanjiRecognizeBloc.predict(points, canvasSize);
  }

  Widget _buildRecognitionError() {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              'Could not recognize your handwriting. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            TextButton(
              onPressed: _predictDrawing,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTopForPhone() {
    return Container(
      color: Theme.of(context).primaryColor,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height / 2,
      ),
      height:
          MediaQuery.of(context).size.width -
          MediaQuery.of(context).padding.top,
      width: MediaQuery.of(context).size.width,
      child: StreamBuilder<List<Kanji>>(
        stream: kanjiRecognizeBloc.predictedKanji,
        initialData: const <Kanji>[],
        builder: (_, AsyncSnapshot<List<Kanji>> snapshot) {
          if (snapshot.hasError) {
            return _buildRecognitionError();
          }
          final List<Kanji> kanjis = snapshot.data!;
          if (kanjis.isEmpty) {
            return const Center(
              child: Text(
                r'Empty ¯\_(ツ)_/¯',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final List<Widget> children = <Widget>[];

          for (final Kanji k in kanjis) {
            debugPrint(k.kanji);
            children
              ..add(
                Material(
                  color: Colors.transparent,
                  child: KanjiListTile(kanji: k),
                ),
              )
              ..add(const Divider(height: 0));
          }

          children
            ..removeLast()
            ..add(const SizedBox(height: 360));

          return ListView(controller: scrollController, children: children);
        },
      ),
    );
  }

  Widget buildTopForTablet() {
    return Container(
      color: Theme.of(context).primaryColor,
      // constraints: BoxConstraints(maxHeight:
      // MediaQuery.of(context).size.height / 2),
      height: MediaQuery.of(context).size.height - 460,
      width: MediaQuery.of(context).size.width,
      child: StreamBuilder<List<Kanji>>(
        stream: kanjiRecognizeBloc.predictedKanji,
        initialData: const <Kanji>[],
        builder: (_, AsyncSnapshot<List<Kanji>> snapshot) {
          if (snapshot.hasError) {
            return _buildRecognitionError();
          }
          final List<Kanji> kanjis = snapshot.data!;
          if (kanjis.isEmpty) {
            return const Center(
              child: Text(
                r'Empty ¯\_(ツ)_/¯',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: <Widget>[
                ...kanjis.map((Kanji k) => KanjiListTile(kanji: k)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildForPhone() {
    return Container(
      height: MediaQuery.of(context).size.width,
      width: MediaQuery.of(context).size.width,
      decoration: const BoxDecoration(color: Colors.white),
      child: Builder(
        builder: (BuildContext context) {
          return GestureDetector(
            onPanUpdate: (DragUpdateDetails details) {
              setState(() {
                final RenderBox renderBox =
                    context.findRenderObject()! as RenderBox;
                points.add(renderBox.globalToLocal(details.globalPosition));
              });
            },
            onPanStart: (DragStartDetails details) {
              setState(() {
                final RenderBox renderBox =
                    context.findRenderObject()! as RenderBox;
                points.add(renderBox.globalToLocal(details.globalPosition));
              });
            },
            onPanEnd: (DragEndDetails details) {
              points.add(null);

              _predictDrawing();
            },
            child: ClipRect(
              child: CustomPaint(
                size: Size(
                  MediaQuery.of(context).size.width,
                  MediaQuery.of(context).size.width,
                ),
                painter: DrawingPainter(offsetPoints: points),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildForTablet() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 360, maxWidth: 360),
      height: 360,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black54, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Builder(
        builder: (BuildContext context) {
          return GestureDetector(
            onPanUpdate: (DragUpdateDetails details) {
              setState(() {
                final RenderBox renderBox =
                    context.findRenderObject()! as RenderBox;
                points.add(renderBox.globalToLocal(details.globalPosition));
              });
            },
            onPanStart: (DragStartDetails details) {
              setState(() {
                final RenderBox renderBox =
                    context.findRenderObject()! as RenderBox;
                points.add(renderBox.globalToLocal(details.globalPosition));
              });
            },
            onPanEnd: (DragEndDetails details) {
              points.add(null);

              _predictDrawing();
            },
            child: ClipRect(
              child: CustomPaint(
                size: Size(
                  MediaQuery.of(context).size.width,
                  MediaQuery.of(context).size.width,
                ),
                painter: DrawingPainter(offsetPoints: points),
              ),
            ),
          );
        },
      ),
    );
  }
}
