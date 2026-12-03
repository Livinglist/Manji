import 'dart:io';

import 'package:feature_discovery/feature_discovery.dart'
    hide SharedPreferencesProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/bloc/siri_suggestion_bloc.dart';
import 'package:kanji_dictionary/resource/db_provider.dart';
import 'package:kanji_dictionary/resource/firebase_auth_provider.dart';
import 'package:kanji_dictionary/resource/shared_preferences_provider.dart';
import 'package:kanji_dictionary/resource/siri_suggestions.dart';
import 'package:kanji_dictionary/ui/components/home_page_background.dart';
import 'package:kanji_dictionary/ui/home_page.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await SharedPreferencesProvider.instance.initSharedPrefs();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  bool initialized = false;
  CrossFadeState crossFadeState = CrossFadeState.showSecond;

  @override
  void initState() {
    super.initState();

    //This is for Siri suggestion.
    FlutterSiriSuggestions.instance.configure(
      onLaunch: (Map<String, Object?> message) async {
        final String? siriKanji = message['key'] as String?;
        if (siriKanji == null) return;
        debugPrint('Siri suggestion kanji is $siriKanji');
        SiriSuggestionBloc.instance.suggest(siriKanji);
      },
    );

    SettingsBloc.instance.init();
  }

  @override
  Widget build(BuildContext context) {
    return FeatureDiscovery(
      child: StreamBuilder<ThemeMode>(
        stream: SettingsBloc.instance.themeMode,
        initialData: ThemeMode.system,
        builder: (BuildContext _, AsyncSnapshot<ThemeMode> themeSnapshot) {
          final ThemeMode themeMode = themeSnapshot.data!;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Manji',
            theme: ThemeData(
              useMaterial3: false,
              primaryColor: Colors.grey[700],
              primarySwatch: Colors.grey,
            ),
            darkTheme: ThemeData(
              useMaterial3: false,
              primaryColor: Colors.black,
              primarySwatch: Colors.grey,
            ),
            themeMode: themeMode,
            home: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: FutureBuilder<Object>(
                future: DBProvider.db.initDB(),
                builder: (BuildContext _, AsyncSnapshot<Object> dbSnapshot) {
                  if (dbSnapshot.hasData) {
                    return StreamBuilder<List<Kanji>>(
                      stream: KanjiBloc.instance.allKanjis,
                      builder:
                          (
                            BuildContext _,
                            AsyncSnapshot<List<Kanji>> snapshot,
                          ) {
                            if (snapshot.hasData) {
                              return const HomePage();
                            } else {
                              KanjiBloc.instance.getAllKanjis();
                              FirebaseAuthProvider.instance.checkForUpdates();
                              return Platform.isAndroid
                                  ? const Scaffold(
                                      body: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : Scaffold(
                                      appBar: AppBar(
                                        elevation: 0,
                                        title: const Text('Manji'),
                                        centerTitle: false,
                                      ),
                                      drawer: Container(),
                                      body: const HomePageBackground(),
                                    );
                            }
                          },
                    );
                  }

                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
