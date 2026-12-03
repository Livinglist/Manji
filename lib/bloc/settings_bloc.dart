import 'package:kanji_dictionary/models/font_selection.dart';
import 'package:kanji_dictionary/resource/shared_preferences_provider.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:rxdart/rxdart.dart';

export 'package:kanji_dictionary/models/font_selection.dart';
export 'package:kanji_dictionary/resource/constants.dart';

class SettingsBloc {
  SettingsBloc._();

  final BehaviorSubject<ThemeMode> _themeModeFetcher =
      BehaviorSubject<ThemeMode>();
  final BehaviorSubject<FontSelection> _fontFetcher =
      BehaviorSubject<FontSelection>();

  static final SettingsBloc instance = SettingsBloc._();

  Stream<ThemeMode> get themeMode => _themeModeFetcher.stream;

  Stream<FontSelection> get fontSelection => _fontFetcher.stream;

  FontSelection tempFontSelection = FontSelection.handwriting;

  void init() {
    SharedPreferencesProvider.instance.themeMode.then(
      (ThemeMode val) => _themeModeFetcher.sink.add(val),
    );
    SharedPreferencesProvider.instance.fontSelection.then((FontSelection val) {
      tempFontSelection = val;
      _fontFetcher.sink.add(val);
    });
  }

  void setThemeMode(ThemeMode themeMode) {
    SharedPreferencesProvider.instance.setThemeMode(themeMode);
    _themeModeFetcher.sink.add(themeMode);
  }

  void setFont(FontSelection fontSelection) {
    SharedPreferencesProvider.instance.setFont(fontSelection);
    tempFontSelection = fontSelection;
    _fontFetcher.sink.add(fontSelection);
  }

  void dispose() {
    _themeModeFetcher.close();
    _fontFetcher.close();
  }
}
