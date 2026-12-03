import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:kanji_dictionary/bloc/settings_bloc.dart';
import 'package:kanji_dictionary/resource/firebase_auth_provider.dart';
import 'package:kanji_dictionary/resource/in_app_repo.dart';
import 'package:kanji_dictionary/resource/repository.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late final StreamSubscription<List<PurchaseDetails>> _purchaseSubscription;
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _purchaseSubscription = InAppRepo().purchaseStream.listen((
      List<PurchaseDetails> purchaseDetails,
    ) {
      if (mounted && purchaseDetails.isNotEmpty) {
        if (purchaseDetails.first.pendingCompletePurchase) {
          InAppRepo().completePurchase(purchaseDetails.first);
        }
        if (purchaseDetails.first.status == PurchaseStatus.purchased) {
          showCoffeePurchasedDialog();
        }
      }
    });
  }

  @override
  void dispose() {
    unawaited(_purchaseSubscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: 0,
        title: FuriganaText(
          text: '設定',
          tokens: <Token>[Token(text: '設定', furigana: 'せってい')],
          style: const TextStyle(fontSize: 20),
        ),
      ),
      body: ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          StreamBuilder<User?>(
            stream: FirebaseAuthProvider.instance.onAuthStateChanged,
            builder: (BuildContext _, AsyncSnapshot<User?> snapshot) {
              final User? user = snapshot.data;

              if (user != null) {
                return ListTile(
                  leading: const Icon(
                    FontAwesomeIcons.signOut,
                    color: Colors.white,
                    size: 22,
                  ),
                  title: const Text(
                    'Sign out',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    user.email ?? '',
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: FirebaseAuthProvider.instance.signOut,
                );
              }

              return ListTile(
                leading: const Icon(
                  FontAwesomeIcons.signIn,
                  color: Colors.white,
                  size: 22,
                ),
                title: const Text(
                  'Sign in',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: _isSigningIn ? null : _signIn,
              );
            },
          ),
          const Divider(height: 0),
          StreamBuilder<FontSelection>(
            stream: SettingsBloc.instance.fontSelection,
            builder: (BuildContext _, AsyncSnapshot<FontSelection> snapshot) {
              String subtitle = '';

              if (snapshot.hasData) {
                switch (snapshot.data!) {
                  case FontSelection.handwriting:
                    subtitle = 'Handwriting';
                  case FontSelection.print:
                    subtitle = 'Print';
                }
              }

              return ListTile(
                leading: Icon(
                  snapshot.data == FontSelection.print
                      ? FontAwesomeIcons.font
                      : FontAwesomeIcons.pen,
                  color: Colors.white,
                ),
                title: const Text(
                  'Font',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54),
                ),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (BuildContext _) {
                      return StreamBuilder<FontSelection>(
                        stream: SettingsBloc.instance.fontSelection,
                        builder:
                            (
                              BuildContext _,
                              AsyncSnapshot<FontSelection> snapshot,
                            ) {
                              if (snapshot.hasData) {
                                final FontSelection mode = snapshot.data!;

                                return AlertDialog(
                                  content: RadioGroup<FontSelection>(
                                    groupValue: mode,
                                    onChanged: (FontSelection? value) {
                                      if (value != null) {
                                        SettingsBloc.instance.setFont(value);
                                      }
                                    },
                                    child: const Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        RadioListTile<FontSelection>(
                                          value: FontSelection.handwriting,
                                          title: Text(
                                            'Handwriting',
                                            style: TextStyle(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        RadioListTile<FontSelection>(
                                          value: FontSelection.print,
                                          title: Text(
                                            'Print',
                                            style: TextStyle(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return Container();
                            },
                      );
                    },
                  );
                },
              );
            },
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(
              Icons.swap_horiz,
              color: Colors.white,
              size: 26,
            ),
            title: const Text(
              'Transfer my data',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Transfer your data to a another device',
              style: TextStyle(color: Colors.white54),
            ),
            onTap: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Data Transfer is not yet available',
                    style: TextStyle(color: Colors.black),
                  ),
                  backgroundColor: Colors.yellow,
                  action: SnackBarAction(
                    label: 'Dismiss',
                    onPressed: () =>
                        ScaffoldMessenger.of(context).hideCurrentSnackBar(),
                  ),
                ),
              );
            },
          ),
          const Divider(height: 0),
          StreamBuilder<ThemeMode>(
            stream: SettingsBloc.instance.themeMode,
            builder: (BuildContext _, AsyncSnapshot<ThemeMode> snapshot) {
              String subtitle = '';

              if (snapshot.hasData) {
                switch (snapshot.data!) {
                  case ThemeMode.system:
                    subtitle = 'System';
                  case ThemeMode.light:
                    subtitle = 'Light';
                  case ThemeMode.dark:
                    subtitle = 'Dark';
                }
              }

              return ListTile(
                leading: const Icon(Icons.stream, color: Colors.white),
                title: const Text(
                  'Theme',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54),
                ),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (BuildContext _) {
                      return StreamBuilder<ThemeMode>(
                        stream: SettingsBloc.instance.themeMode,
                        builder:
                            (
                              BuildContext _,
                              AsyncSnapshot<ThemeMode> snapshot,
                            ) {
                              if (snapshot.hasData) {
                                final ThemeMode mode = snapshot.data!;

                                return AlertDialog(
                                  content: RadioGroup<ThemeMode>(
                                    groupValue: mode,
                                    onChanged: (ThemeMode? value) {
                                      if (value != null) {
                                        SettingsBloc.instance.setThemeMode(
                                          value,
                                        );
                                      }
                                    },
                                    child: const Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        RadioListTile<ThemeMode>(
                                          value: ThemeMode.light,
                                          title: Text(
                                            'Light',
                                            style: TextStyle(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        RadioListTile<ThemeMode>(
                                          value: ThemeMode.dark,
                                          title: Text(
                                            'Dark',
                                            style: TextStyle(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        RadioListTile<ThemeMode>(
                                          value: ThemeMode.system,
                                          title: Text(
                                            'System',
                                            style: TextStyle(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return Container();
                            },
                      );
                    },
                  );
                },
              );
            },
          ),
          const Divider(height: 0),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: FutureBuilder<bool>(
              future: repo.getIsUpdated(),
              builder: (BuildContext _, AsyncSnapshot<bool> snapshot) {
                if (snapshot.hasData) {
                  final bool isUpdated = snapshot.data!;
                  if (isUpdated) {
                    return ListTile(
                      leading: const Icon(Icons.wrap_text, color: Colors.white),
                      title: const Text(
                        'Update database',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: const Text(
                        'Keeping dictionary database up to date '
                        'increases the accuracy and reliability \n'
                        '(Your database is up to date)',
                        style: TextStyle(color: Colors.white54),
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Your database is up to date',
                              style: TextStyle(color: Colors.black),
                            ),
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .secondary,
                            action: SnackBarAction(
                              label: 'Dismiss',
                              onPressed: () =>
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar(),
                              textColor: Colors.blueGrey,
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    return ListTile(
                      leading: const Icon(Icons.wrap_text, color: Colors.white),
                      title: const Text(
                        'Update database',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: const Text(
                        'Keeping dictionary database up to date '
                        'increases the accuracy and reliability \n'
                        '(Your database needs to be updated)',
                        style: TextStyle(color: Colors.white54),
                      ),
                      onTap: () {
                        repo.fetchUpdates().then((_) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'Database has been updated successfully',
                                style: TextStyle(color: Colors.black),
                              ),
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .secondary,
                              action: SnackBarAction(
                                label: 'Dismiss',
                                onPressed: () =>
                                    ScaffoldMessenger.of(context)
                                        .hideCurrentSnackBar(),
                                textColor: Colors.blueGrey,
                              ),
                            ),
                          );
                        });
                      },
                    );
                  }
                } else {
                  return const ListTile(
                    leading: Icon(Icons.wrap_text, color: Colors.white),
                    title: Text(
                      'Update database',
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      'Keeping dictionary database up to date '
                      'increases the accuracy and reliability',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }
              },
            ),
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(
              FontAwesomeIcons.coffeeTogo,
              color: Colors.brown,
            ),
            title: const Text(
              'Buy me a coffee',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'If you like this app',
              style: TextStyle(color: Colors.white54),
            ),
            onTap: () async {
              await InAppRepo().purchaseCoffee();
            },
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.person, color: Colors.white),
            title: const Text(
              'About me',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () async {
              final Uri url = Uri.parse('https://github.com/Livinglist');

              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.inAppWebView);
              } else {
                throw StateError('Could not launch $url');
              }
            },
          ),
          const Divider(height: 0),
          ListTileTheme(
            textColor: Colors.white70,
            child: AboutListTile(
              applicationIcon: SizedBox(
                height: 50,
                width: 50,
                child: Image.asset('data/1024.png', fit: BoxFit.contain),
              ),
              applicationName: 'Manji',
              applicationVersion: 'v2.5.6',
              aboutBoxChildren: <Widget>[
                ElevatedButton(
                  onPressed: () {
                    launchUrl(Uri.parse('https://livinglist.github.io'));
                  },
                  child: const Row(
                    children: <Widget>[
                      Icon(FontAwesomeIcons.addressCard),
                      SizedBox(width: 12),
                      Text('Developer'),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    launchUrl(Uri.parse('https://github.com/Livinglist/Manji'));
                  },
                  child: const Row(
                    children: <Widget>[
                      Icon(FontAwesomeIcons.github),
                      SizedBox(width: 12),
                      Text('Source Code'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signIn() async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);
    try {
      final SignInMethod? method = await getSignInMethod();
      if (!mounted || method == null) return;
      switch (method) {
        case SignInMethod.apple:
          await FirebaseAuthProvider.instance.signInApple();
        case SignInMethod.google:
          await FirebaseAuthProvider.instance.signInGoogle();
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final String message =
          error.code == 'account-exists-with-different-credential'
          ? 'This legacy account needs to be linked to Apple or Google. '
                'Contact the app maintainer to migrate it before signing in.'
          : 'Could not sign in. Please try again or contact the app '
                'maintainer if the problem continues.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on Object catch (error) {
      if (!mounted) return;
      final String message = error is UnsupportedError
          ? 'This sign-in method is unavailable on this device.'
          : 'Could not sign in. Please try again or contact the app '
                'maintainer if the problem continues.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  void showCoffeePurchasedDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext _) {
        return AlertDialog(
          title: const Text('Thank You!'),
          content: const Text('You just fed the developer a cup of coffee.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('You are welcome.'),
            ),
          ],
        );
      },
    );
  }

  Future<SignInMethod?> getSignInMethod() {
    return showCupertinoModalPopup<SignInMethod>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        message: const Text('Sign In Via'),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: <Widget>[
          CupertinoActionSheetAction(
            child: const Text('Apple', style: TextStyle(color: Colors.blue)),
            onPressed: () => Navigator.pop(context, SignInMethod.apple),
          ),
          CupertinoActionSheetAction(
            child: const Text('Google', style: TextStyle(color: Colors.blue)),
            onPressed: () => Navigator.pop(context, SignInMethod.google),
          ),
        ],
      ),
    ).then((SignInMethod? value) => value);
  }
}
