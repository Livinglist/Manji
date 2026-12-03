import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_tile.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:material_ui/material_ui.dart';

//typedef void StringCallback(String str);

class KanjiListView extends StatelessWidget {
  const KanjiListView({
    super.key,
    required this.kanjis,
    this.fallBackFont,
    this.onLongPressed,
    this.canRemove = false,
    this.scrollController,
    this.scrollPhysics = const AlwaysScrollableScrollPhysics(),
  });

  final List<Kanji> kanjis;
  final String? fallBackFont;
  final ValueChanged<String>? onLongPressed;
  final bool canRemove;
  final ScrollController? scrollController;
  final ScrollPhysics scrollPhysics;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: scrollPhysics,
      shrinkWrap: true,
      controller: scrollController,
      itemBuilder: (_, int index) {
        return KanjiListTile(
          kanji: kanjis[index],
          onLongPressed: onLongPressed,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => KanjiDetailPage(kanji: kanjis[index]),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemCount: kanjis.length,
    );
  }
}
