import 'dart:convert';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/text_recognize_bloc.dart';
import 'package:kanji_dictionary/ui/components/furigana_text.dart';
import 'package:kanji_dictionary/ui/components/kanji_grid_view.dart';
import 'package:kanji_dictionary/ui/components/kanji_list_view.dart';
import 'package:kanji_dictionary/utils/string_extension.dart';
import 'package:material_ui/material_ui.dart';

class TextRecognizePage extends StatefulWidget {
  const TextRecognizePage({super.key, required this.imageSource});

  final ImageSource imageSource;

  @override
  _TextRecognizePageState createState() => _TextRecognizePageState();
}

class _TextRecognizePageState extends State<TextRecognizePage> {
  final ScrollController scrollController = ScrollController();
  String text = '';
  List<Kanji> kanjis = <Kanji>[];
  bool didChooseImage = false;
  bool showShadow = false;
  bool showGrid = false;
  late ImageSource imageSource;
  String? lastImageBase64;

  Future<void> getImage() async {
    final XFile? image = await ImagePicker().pickImage(
      source: imageSource,
      imageQuality: 85,
    );

    if (image == null || !mounted) {
      return;
    }

    setState(() {
      textRecognizeBloc.reset();
      didChooseImage = true;
    });

    final Uint8List bytes = await image.readAsBytes();
    final String base64Str = base64Encode(bytes);
    lastImageBase64 = base64Str;
    await textRecognizeBloc.extractTextFromImage(base64Str);
  }

  Future<ImageSource?> getImageSource() {
    return showCupertinoModalPopup<ImageSource>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        message: const Text('Choose an image to detect kanji from'),
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: <Widget>[
          CupertinoActionSheetAction(
            child: const Text('Camera', style: TextStyle(color: Colors.blue)),
            onPressed: () {
              Navigator.pop(context, ImageSource.camera);
            },
          ),
          CupertinoActionSheetAction(
            child: const Text('Gallery', style: TextStyle(color: Colors.blue)),
            onPressed: () {
              Navigator.pop(context, ImageSource.gallery);
            },
          ),
        ],
      ),
    ).then((ImageSource? value) => value);
  }

  @override
  void initState() {
    imageSource = widget.imageSource;
    getImage();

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
    return StreamBuilder<String?>(
      stream: textRecognizeBloc.text,
      builder: (_, AsyncSnapshot<String?> snapshot) {
        text = snapshot.data ?? '';

        if (text.isNotEmpty) {
          kanjis = text
              .getKanjis()
              .where(
                (String str) =>
                    KanjiBloc.instance.allKanjisMap.containsKey(str),
              )
              .map((String str) => KanjiBloc.instance.allKanjisMap[str]!)
              .toList();
        }

        Widget body;

        if (!didChooseImage) {
          body = const Center(
            child: Text(
              'Choose an image first.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        } else if (snapshot.hasError) {
          body = Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    'Could not read this image. Please try again '
                    'or choose another image.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  TextButton(
                    onPressed: () {
                      final String? image = lastImageBase64;
                      if (image != null) {
                        textRecognizeBloc.extractTextFromImage(image);
                      }
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData) {
          body = const Center(child: CircularProgressIndicator());
        } else if (text.isEmpty || kanjis.isEmpty) {
          body = const Center(
            child: Text(
              'No kanji was found in the image.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        } else {
          body = SingleChildScrollView(
            controller: scrollController,
            child: Flex(
              direction: Axis.vertical,
              children: <Widget>[
                Text(text, style: const TextStyle(color: Colors.white)),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8, left: 20),
                    child: Text(
                      'Found ${kanjis.length} kanji in the image:',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                if (showGrid)
                  KanjiGridView(
                    kanjis: kanjis,
                    scrollPhysics: const NeverScrollableScrollPhysics(),
                  )
                else
                  KanjiListView(
                    kanjis: kanjis,
                    scrollPhysics: const NeverScrollableScrollPhysics(),
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            actions: <Widget>[
              if (didChooseImage && snapshot.hasData)
                IconButton(
                  icon: AnimatedCrossFade(
                    firstChild: const Icon(
                      Icons.view_headline,
                      color: Colors.white,
                    ),
                    secondChild: const Icon(
                      Icons.view_comfy,
                      color: Colors.white,
                    ),
                    crossFadeState: showGrid
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    duration: const Duration(milliseconds: 200),
                  ),
                  onPressed: () {
                    setState(() {
                      showGrid = !showGrid;
                    });
                  },
                ),
            ],
            title: FuriganaText(
              text: '画像漢字認識',
              tokens: <Token>[
                Token(text: '画像', furigana: 'がぞう'),
                Token(text: '漢字', furigana: 'かんじ'),
                Token(text: '認識', furigana: 'にんしき'),
              ],
              style: const TextStyle(fontSize: 18),
            ),
            elevation: showShadow ? 8 : 0,
          ),
          backgroundColor: Theme.of(context).primaryColor,
          body: body,
          floatingActionButton: FloatingActionButton(
            onPressed: () => getImageSource().then((ImageSource? val) {
              if (val != null) {
                imageSource = val;
                getImage();
              }
            }),
            tooltip: 'Pick Image',
            child: const Icon(Icons.add_a_photo),
          ),
        );
      },
    );
  }
}
