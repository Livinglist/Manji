import 'package:kanji_dictionary/resource/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class KanjiBlock extends StatefulWidget {
  KanjiBlock({required this.kanjiStr, this.scaleFactor = 1})
    : assert(kanjiStr.length == 1, 'Provide exactly one kanji.'),
      super(key: UniqueKey());

  final String kanjiStr;
  final double scaleFactor;

  @override
  _KanjiBlockState createState() => _KanjiBlockState();
}

class _KanjiBlockState extends State<KanjiBlock> {
  VideoPlayerController? videoController;
  bool isPlaying = false;

  @override
  void initState() {
    loadVideo();

    super.initState();
  }

  Future<void> loadVideo() async {
    if (allVideoFiles.contains(widget.kanjiStr)) {
      setState(() {
        videoController =
            VideoPlayerController.asset(
                Uri.encodeFull('video/${widget.kanjiStr}.mp4'),
              )
              ..initialize().then((_) {
                setState(() {});
              })
              ..addListener(() async {
                if (videoController != null && mounted) {
                  if ((await videoController!.position ?? Duration.zero) >=
                          videoController!.value.duration &&
                      isPlaying) {
                    await videoController!.pause();
                    await videoController!.seekTo(Duration.zero);
                    if (!mounted) return;

                    setState(() {
                      isPlaying = false;
                    });
                  }
                }
              });
      });
    }
  }

  @override
  void dispose() {
    videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(child: Image.asset('data/matts.png')),
        if (isPlaying == false)
          Align(
            child: Center(
              child: Hero(
                tag: widget.kanjiStr,
                child: Material(
                  // Keep the text style stable during the Hero transition.
                  color: Colors.transparent,
                  child: Text(
                    widget.kanjiStr,
                    style: const TextStyle(
                      fontFamily: 'strokeOrders',
                      fontSize: 128,
                    ),
                    textScaler: TextScaler.linear(widget.scaleFactor),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        if (videoController != null &&
            videoController!.value.isInitialized &&
            isPlaying == true)
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FutureBuilder<void>(
                  future: videoController!.initialize(),
                  builder: (_, AsyncSnapshot<void> snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      return AspectRatio(
                        aspectRatio: videoController!.value.aspectRatio,
                        // Use the VideoPlayer widget to display the video.
                        child: VideoPlayer(videoController!),
                      );
                    } else {
                      return Container();
                    }
                  },
                ),
              ),
            ),
          ),
        if (isPlaying) Positioned.fill(child: Image.asset('data/matts.png')),
        if (videoController != null &&
            videoController!.value.isInitialized &&
            isPlaying == false)
          Positioned.fill(
            child: Center(
              child: Opacity(
                opacity: 0.7,
                child: Material(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        isPlaying = true;
                        videoController!.play();
                      });
                    },
                    child: const Icon(Icons.play_arrow),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
