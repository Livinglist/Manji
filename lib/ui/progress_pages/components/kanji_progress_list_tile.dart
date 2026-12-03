import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/ui/kanji_detail_page/kanji_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class KanjiProgressListTile extends StatelessWidget {
  const KanjiProgressListTile({
    super.key,
    required this.kanji,
    this.onLongPressed,
    this.onTap,
  });

  final Kanji kanji;
  final ValueChanged<String>? onLongPressed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        if (onTap != null) {
          onTap?.call();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => KanjiDetailPage(kanji: kanji),
            ),
          );
        }
      },
      onLongPress: () {
        if (onLongPressed != null) {
          onLongPressed?.call(kanji.kanji);
        }
      },
      leading: SizedBox(
        width: 28,
        height: 28,
        child: Center(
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
                        fontSize: 28,
                        fontFamily: snapshot.data! == FontSelection.handwriting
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
      ),
      title: Text(
        'Studied ${kanji.timeStamps.length} '
        '${kanji.timeStamps.length <= 1 ? 'time' : 'times'}',
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(kanji.meaning, style: const TextStyle(color: Colors.grey)),
    );
  }
}
