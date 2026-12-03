import 'package:flutter_test/flutter_test.dart';
import 'package:kanji_dictionary/models/kanji_list.dart';
import 'package:kanji_dictionary/resource/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('existing favorites and custom lists survive initialization', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'favKanjiStrs': <String>['字'],
      'starKanjiStrs': <String>['一'],
      'uids': <String>['existing-list'],
      'existing-listname': 'Study',
      'existing-listkanjis': <String>['字', '一'],
    });
    final SharedPreferencesProvider provider =
        SharedPreferencesProvider.instance;
    await provider.initSharedPrefs();
    await provider.initSharedPrefs();

    expect(provider.getAllFavKanjiStrs(), <String>['字']);
    expect(provider.getAllStarKanjiStrs(), <String>['一']);
    final List<KanjiList> lists = provider.getAllKanjiLists();
    expect(lists, hasLength(1));
    expect(lists.single.uid, 'existing-list');
    expect(lists.single.name, 'Study');
    expect(lists.single.kanjiStrs, <String>['字', '一']);
    expect(provider.lastFetchedAt, isNull);
  });
}
