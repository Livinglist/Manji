import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class StrokeAnimationPlayer extends StatelessWidget {
  const StrokeAnimationPlayer({
    super.key,
    required this.kanjiStr,
    required this.videoController,
  }) : assert(kanjiStr.length == 1, 'Provide exactly one kanji.');

  final String kanjiStr;
  final VideoPlayerController videoController;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: videoController.initialize(),
      builder: (_, AsyncSnapshot<void> snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return AspectRatio(
            aspectRatio: videoController.value.aspectRatio,
            // Use the VideoPlayer widget to display the video.
            child: VideoPlayer(videoController),
          );
        } else {
          return Container();
        }
      },
    );
  }
}
