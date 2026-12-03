import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:kanji_dictionary/utils/device.dart';
import 'package:material_ui/material_ui.dart';

typedef StringCallback = void Function(String str);

class KanjiGridView extends StatelessWidget {
  const KanjiGridView({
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
  final StringCallback? onLongPressed;
  final bool canRemove;
  final ScrollController? scrollController;
  final ScrollPhysics scrollPhysics;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return GridView.count(
      controller: scrollController,
      shrinkWrap: true,
      crossAxisCount: Device.get().isTablet ? (width < 505 ? 5 : 10) : 5,
      physics: scrollPhysics,
      children: List<Widget>.generate(kanjis.length, (int index) {
        final Kanji kanji = kanjis[index];
        return Center(
          child: InkWell(
            child: SizedBox(
              width: MediaQuery.of(context).size.width / 5,
              height: MediaQuery.of(context).size.width / 5,
              child: Stack(
                children: <Widget>[
                  Align(
                    child: Hero(
                      tag: kanji.kanji,
                      child: Material(
                        color: Colors.transparent,
                        child: StreamBuilder<FontSelection>(
                          key: ObjectKey(kanji.kanji),
                          stream: SettingsBloc.instance.fontSelection,
                          initialData: SettingsBloc.instance.tempFontSelection,
                          builder: (_, AsyncSnapshot<FontSelection> snapshot) {
                            if (snapshot.hasData) {
                              return Text(
                                kanji.kanji,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontFamily:
                                      snapshot.data! ==
                                          FontSelection.handwriting
                                      ? Fonts.kazei
                                      : Fonts.ming,
                                ),
                              );
                            }
                            return Container();
                          },
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4,
                    top: 4,
                    child: Text(
                      (index + 1).toString(),
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.white24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => KanjiDetailPage(kanji: kanji),
                ),
              );
            },
            onLongPress: () {
              if (onLongPressed != null) {
                onLongPressed?.call(kanjis[index].kanji);
              }
            },
          ),
        );
      }),
    );
  }
}
