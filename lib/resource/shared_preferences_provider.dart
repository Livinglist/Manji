import 'package:kanji_dictionary/models/font_selection.dart';
import 'package:kanji_dictionary/models/kanji_list.dart';
import 'package:kanji_dictionary/resource/constants.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesProvider {
  SharedPreferencesProvider() {
    initSharedPrefs();
  }
  SharedPreferencesProvider._() {
    if (_preferences == null) initSharedPrefs();
  }

  static SharedPreferences? _preferences;
  static Future<void>? _initialization;

  static SharedPreferences get _sharedPreferences => _preferences!;

  static final SharedPreferencesProvider instance =
      SharedPreferencesProvider._();

  Future<void> initSharedPrefs() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    _preferences = await SharedPreferences.getInstance();
    if (!_sharedPreferences.containsKey(Keys.favKanjiStrsKey)) {
      await _sharedPreferences.setStringList(Keys.favKanjiStrsKey, <String>[]);
      await _sharedPreferences.setStringList(Keys.starKanjiStrsKey, <String>[
        '字',
      ]);
      final KanjiList list = KanjiList(
        name: 'My list',
        kanjiStrs: <String>['一', '二', '三'],
      );
      addKanjiList(list);
    }
  }

  List<String> getAllFavKanjiStrs() =>
      _sharedPreferences.getStringList(Keys.favKanjiStrsKey) ?? <String>[];

  List<String> uids = <String>[];

  void addFav(String kanjiStr) {
    final List<String> favKanjiStrs = getAllFavKanjiStrs()..add(kanjiStr);
    _sharedPreferences.setStringList(Keys.favKanjiStrsKey, favKanjiStrs);
  }

  void removeFav(String kanjiStr) {
    final List<String> favKanjiStrs = getAllFavKanjiStrs()..remove(kanjiStr);
    _sharedPreferences.setStringList(Keys.favKanjiStrsKey, favKanjiStrs);
  }

  List<String> getAllStarKanjiStrs() =>
      _sharedPreferences.getStringList(Keys.starKanjiStrsKey) ?? <String>[];

  void addStar(String kanjiStr) {
    final List<String> starKanjiStrs = getAllStarKanjiStrs()..add(kanjiStr);
    _sharedPreferences.setStringList(Keys.starKanjiStrsKey, starKanjiStrs);
  }

  void removeStar(String kanjiStr) {
    final List<String> starKanjiStrs = getAllStarKanjiStrs()..remove(kanjiStr);
    _sharedPreferences.setStringList(Keys.starKanjiStrsKey, starKanjiStrs);
  }

  List<KanjiList> getAllKanjiLists() {
    uids = _sharedPreferences.getStringList(Keys.uidsKey) ?? <String>[];
    final List<KanjiList> kanjiLists = <KanjiList>[];
    for (final String uid in uids) {
      kanjiLists.add(getKanjiListByUid(uid));
    }
    return kanjiLists;
  }

  void addKanjiList(KanjiList kanjiList) {
    uids.add(kanjiList.uid);
    _sharedPreferences
      ..setStringList(Keys.uidsKey, uids)
      ..setStringList('${kanjiList.uid}kanjis', kanjiList.kanjiStrs)
      ..setString('${kanjiList.uid}name', kanjiList.name);
  }

  void updateKanjiListKanjis(KanjiList kanjiList) {
    _sharedPreferences.setStringList(
      '${kanjiList.uid}kanjis',
      kanjiList.kanjiStrs,
    );
  }

  void updateKanjiListName(KanjiList kanjiList) {
    _sharedPreferences.setString('${kanjiList.uid}name', kanjiList.name);
  }

  void deleteKanjiList(KanjiList kanjiList) {
    uids.remove(kanjiList.uid);
    _sharedPreferences
      ..setStringList(Keys.uidsKey, uids)
      ..remove('${kanjiList.uid}kanjis')
      ..remove('${kanjiList.uid}name');
  }

  void setThemeMode(ThemeMode themeMode) {
    _sharedPreferences.setInt(Keys.themeModeKey, themeMode.index);
  }

  Future<ThemeMode> get themeMode =>
      SharedPreferences.getInstance().then((SharedPreferences prefs) {
        final bool set = prefs.containsKey(Keys.themeModeKey);
        if (set) {
          final int index =
              prefs.getInt(Keys.themeModeKey) ?? ThemeMode.system.index;
          return ThemeMode.values.elementAt(index);
        } else {
          prefs.setInt(Keys.themeModeKey, ThemeMode.system.index);
          return ThemeMode.system;
        }
      });

  void setFont(FontSelection fontSelection) {
    _sharedPreferences.setInt(Keys.fontKey, fontSelection.index);
  }

  Future<FontSelection> get fontSelection =>
      SharedPreferences.getInstance().then((SharedPreferences prefs) {
        final bool set = prefs.containsKey(Keys.fontKey);
        if (set) {
          final int index =
              prefs.getInt(Keys.fontKey) ?? FontSelection.handwriting.index;
          return FontSelection.values.elementAt(index);
        } else {
          prefs.setInt(Keys.fontKey, FontSelection.handwriting.index);
          return FontSelection.handwriting;
        }
      });

  KanjiList getKanjiListByUid(String uid) {
    final List<String> kanjiStrs =
        _sharedPreferences.getStringList('${uid}kanjis') ?? <String>[];
    final String name = _sharedPreferences.getString('${uid}name') ?? '';
    final KanjiList list = KanjiList.from(
      uid: uid,
      name: name,
      kanjiStrs: kanjiStrs,
    );
    return list;
  }

  bool getIsFirstTimeUser() {
    final bool res = !_sharedPreferences.containsKey('mark');
    if (!res) _sharedPreferences.setBool('mark', true);
    return res;
  }

  Future<bool> get isFirstTimeUser =>
      SharedPreferences.getInstance().then((SharedPreferences prefs) {
        final bool res = !prefs.containsKey('mark');
        prefs.setBool('mark', true);
        return res;
      });

  int? get lastFetchedAt => _sharedPreferences.getInt(Keys.lastFetchedAtKey);

  set lastFetchedAt(int timestamp) =>
      _sharedPreferences.setInt(Keys.lastFetchedAtKey, timestamp);
}
