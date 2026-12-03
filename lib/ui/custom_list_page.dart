import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/custom_list_detail_page.dart';
import 'package:material_ui/material_ui.dart';

const TextStyle actionTextStyle = TextStyle(color: Colors.blue);

///This is the page that displays lists created by users
class MyListPage extends StatefulWidget {
  const MyListPage({super.key});

  @override
  _MyListPageState createState() => _MyListPageState();
}

class _MyListPageState extends State<MyListPage> {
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
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: showShadow ? 8 : 0,
        title: FuriganaText(
          text: '漢字リスト',
          tokens: <Token>[Token(text: '漢字', furigana: 'かんじ')],
          style: const TextStyle(fontSize: 20),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: showCreatingDialog,
          ),
        ],
      ),
      body: StreamBuilder<List<KanjiList>>(
        stream: KanjiListBloc.instance.kanjiLists,
        builder: (BuildContext _, AsyncSnapshot<List<KanjiList>> snapshot) {
          if (snapshot.hasData) {
            final List<KanjiList> kanjiLists = snapshot.data!;

            if (kanjiLists.isEmpty) {
              return SizedBox(
                height: 200,
                width: MediaQuery.of(context).size.width,
                child: const Center(
                  child: Text(
                    'When will you start studying！ (╯°Д°）╯',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              );
            }

            return ListView.separated(
              controller: scrollController,
              itemBuilder: (BuildContext _, int index) {
                final KanjiList kanjiList = kanjiLists[index];

                String subtitle = '';

                if (kanjiList.kanjiCount > 0) {
                  subtitle += '${kanjiList.kanjiCount} Kanji';
                }

                if (kanjiList.wordCount > 0) {
                  subtitle +=
                      '${subtitle.isEmpty ? '' : ', '}'
                      '${kanjiList.wordCount} Words';
                }

                if (kanjiList.wordCount == 1) {
                  subtitle = subtitle.substring(0, subtitle.length - 1);
                }

                if (kanjiList.sentenceCount > 0) {
                  subtitle +=
                      '${subtitle.isEmpty ? '' : ', '}'
                      '${kanjiList.sentenceCount} Sentences';
                }

                if (kanjiList.sentenceCount == 1) {
                  subtitle = subtitle.substring(0, subtitle.length - 1);
                }

                if (subtitle.isEmpty) {
                  subtitle = 'Empty';
                }

                return Dismissible(
                  key: ObjectKey(kanjiList),
                  onDismissed: (_) => onDismissed(kanjiList),
                  confirmDismiss: (_) => confirmDelete(kanjiList),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: ListTile(
                    title: Text(
                      kanjiList.name,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      subtitle,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor == Colors.black
                            ? Colors.white60
                            : Colors.black54,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (BuildContext _) =>
                              ListDetailPage(kanjiList: kanjiList),
                        ),
                      );
                    },
                    onLongPress: () => confirmChangeName(kanjiList),
                  ),
                );
              },
              separatorBuilder: (BuildContext _, int index) =>
                  const Divider(height: 0),
              itemCount: kanjiLists.length,
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }

  Future<bool> confirmChangeName(KanjiList kanjiList) async {
    final String listName = kanjiList.name;
    return showCupertinoModalPopup<bool>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: const Text('Choose an action'),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          child: const Text('Cancel', style: actionTextStyle),
          onPressed: () {
            Navigator.pop(context, false);
          },
        ),
        actions: <Widget>[
          CupertinoActionSheetAction(
            child: Text('Edit name of $listName', style: actionTextStyle),
            onPressed: () {
              Navigator.pop(context, true);
              showNameChangingDialog(kanjiList);
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: Text('Remove $listName'),
            onPressed: () {
              Navigator.pop(context, false);
              confirmDelete(kanjiList).then((bool val) {
                if (val) {
                  KanjiListBloc.instance.deleteKanjiList(kanjiList);
                }
              });
            },
          ),
        ],
      ),
    ).then((bool? value) => value ?? false);
  }

  void showNameChangingDialog(KanjiList kanjiList) {
    textEditingController.text = kanjiList.name;
    showDialog<void>(
      context: context,
      builder: (BuildContext _) {
        return AlertDialog(
          title: Text('Edit name of ${kanjiList.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 12),
              TextField(controller: textEditingController),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final String name = textEditingController.text;
                if (name.isNotEmpty) {
                  textEditingController.clear();
                  Navigator.pop(context);
                  KanjiListBloc.instance.changeName(kanjiList, name);
                }
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      debugPrint('clear');
      textEditingController.clear();
    });
  }

  void showCreatingDialog() => showDialog<void>(
    context: context,
    builder: (BuildContext _) {
      return AlertDialog(
        title: const Text('Create a list'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              decoration: const InputDecoration(
                labelText: 'Enter the name of this list',
              ),
              controller: textEditingController,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel', style: actionTextStyle),
          ),
          TextButton(
            onPressed: () {
              final String name = textEditingController.text;
              if (name.isNotEmpty) {
                textEditingController.clear();
                KanjiListBloc.instance.addKanjiList(name);
                Navigator.pop(context);
              }
            },
            child: const Text('Confirm', style: actionTextStyle),
          ),
        ],
      );
    },
  );

  Future<bool> confirmDelete(KanjiList kanjiList) async {
    return showCupertinoModalPopup<bool>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        message: const Text('Are you sure?'),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          child: const Text('Cancel', style: actionTextStyle),
          onPressed: () {
            Navigator.pop(context, false);
          },
        ),
        actions: <Widget>[
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: Text('Remove ${kanjiList.name}'),
            onPressed: () {
              Navigator.pop(context, true);
            },
          ),
        ],
      ),
    ).then((bool? value) => value ?? false);
  }

  void onDismissed(KanjiList kanjiList) {
    debugPrint('on dimissed custom list');
    KanjiListBloc.instance.deleteKanjiList(kanjiList);
  }
}
