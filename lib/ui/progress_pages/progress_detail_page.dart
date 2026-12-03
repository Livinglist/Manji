import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/ui/progress_pages/components/kanji_progress_list_tile.dart';
import 'package:material_ui/material_ui.dart';

///This is the page that displays lists created by users
class ProgressDetailPage extends StatefulWidget {
  ProgressDetailPage({
    super.key,
    required this.kanjis,
    this.title = '',
    int? totalStudied,
  }) : totalStudied =
           totalStudied ??
           kanjis.where((Kanji kanji) => kanji.timeStamps.isNotEmpty).length {
    kanjis.sort(
      (Kanji a, Kanji b) => b.timeStamps.length.compareTo(a.timeStamps.length),
    );
  }

  final List<Kanji> kanjis;
  final String title;
  final int totalStudied;

  @override
  _ProgressDetailPageState createState() => _ProgressDetailPageState();
}

class _ProgressDetailPageState extends State<ProgressDetailPage> {
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController textEditingController = TextEditingController();
  bool showShadow = false;

  @override
  void initState() {
    super.initState();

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
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: showShadow ? 8 : 0,
        title: Text(widget.title),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: Text(
                '${widget.totalStudied}/${widget.kanjis.length}',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        controller: scrollController,
        itemBuilder: (_, int index) {
          return KanjiProgressListTile(kanji: widget.kanjis.elementAt(index));
        },
        separatorBuilder: (_, int index) => const Divider(height: 0),
        itemCount: widget.kanjis.length,
      ),
    );
  }
}
