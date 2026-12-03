import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:html/dom.dart' show Document, Element;
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/models/sentence.dart';
import 'package:kanji_dictionary/models/word.dart';
import 'package:kanji_dictionary/resource/db_provider.dart';
import 'package:kanji_dictionary/resource/firebase_api_provider.dart';

class JishoApiProvider {
  final Client client = Client();

  Stream<Sentence?> fetchSentencesByKanji(
    String kanji, {
    int currentPage = 0,
  }) async* {
    //get the html from
    final Response response = await client.get(
      Uri.parse(
        'https://jisho.org/search/$kanji%20%23sentences?page='
        '${currentPage + 1}',
      ),
    );
    final Document doc = parse(response.body);

    int index = 0;

    // from element we can fetch tokens in a Japanese sentence, each
    // element contains all the tokens of one Japanese sentence
    final List<Element> elements = doc.querySelectorAll(
      '#secondary > div > ul > li',
    );

    final List<Element> engEles = doc.querySelectorAll(
      '#secondary > div > ul > li > div.sentence_content > div > '
      'span.english',
    );

    // the reason we are getting uls is because ul.text contains the full
    // Japanese sentence with punctuations,
    // however it contains both furigana and kanji in its text so we will
    // get rid of them in the end by excluding all
    //the furigana we fetched from elements
    final List<Element> uls = doc.querySelectorAll(
      '#secondary > div > ul > li > div.sentence_content > ul',
    );

    if (elements.isEmpty) {
      yield null;
    }

    for (final Element ele in elements) {
      int childIndex = 1;
      final List<Token> tokens = <Token>[];
      while (true) {
        Element? element = ele.querySelector(
          'div.sentence_content > ul > li:nth-child($childIndex) > '
          'span.unlinked',
        );
        final Element? nextNextElement = ele.querySelector(
          'div.sentence_content > ul > li:nth-child(${childIndex + 2}) '
          '> span.unlinked',
        );
        final Element? nextElement = ele.querySelector(
          'div.sentence_content > ul > li:nth-child(${childIndex + 1}) '
          '> span.unlinked',
        );

        if (element == null && nextElement == null && nextNextElement == null) {
          break;
        }
        if (element == null) {
          childIndex++;
          continue;
        }
        final String japText = element.text;

        element = ele.querySelector(
          'div.sentence_content > ul > li:nth-child($childIndex) > '
          'span.furigana',
        );

        if (element == null) {
          tokens.add(Token(text: japText));
        } else {
          final String furigana = element.text;
          tokens.add(Token(text: japText, furigana: furigana));
        }
        childIndex++;
      }

      String japSentence = uls[index].text;

      for (final Token token in tokens) {
        if (token.furigana == null) continue;
        japSentence = japSentence.replaceAll(token.furigana!, '');
      }

      final Sentence sentence = Sentence(
        tokens: tokens,
        text: japSentence.trim(),
        englishText: engEles[index].text,
      );
      yield sentence;

      index++;
    }

    return;
  }

  Stream<Word> fetchWordsByKanji(String kanji, {int currentPage = 0}) async* {
    final Response response = await client.get(
      Uri.parse(
        'https://jisho.org/search/$kanji%20%23words?page='
        '${currentPage + 1}',
      ),
    );
    final Document doc = parse(response.body);

    //Each wordDiv contains a section for one word
    final List<Element> wordDivs = doc.querySelectorAll('#primary > div > div');

    for (int i = 0; i < wordDivs.length; i++) {
      final Element? furiganaSpan = wordDivs
          .elementAt(i)
          .querySelector(
            'div.concept_light-wrapper.columns.zero-padding > '
            'div.concept_light-readings.japanese.japanese_gothic > div '
            '> span.furigana',
          );
      final Element? textSpan = wordDivs
          .elementAt(i)
          .querySelector(
            'div.concept_light-wrapper.columns.zero-padding > '
            'div.concept_light-readings.japanese.japanese_gothic > div '
            '> span.text',
          );

      final List<Element> meaningDivs = wordDivs
          .elementAt(i)
          .getElementsByClassName('meaning-meaning');
      final StringBuffer meanings = StringBuffer();
      for (final Element meaningDiv in meaningDivs) {
        meanings.write(meaningDiv.text);
      }

      final Word word = Word(
        wordFurigana: furiganaSpan?.text ?? '',
        wordText: textSpan?.text ?? '',
        meanings: meanings.toString(),
      );

      yield word;
    }
  }

  // Future<List<Word>> fetchAllWordsByKanji(String kanji, WordType
  // wordType) async {
  // var response = await
  // client.get('https://jisho.org/search/$kanji%20%23words');
  //    var doc = parse(response.body);
  //
  //    //Each wordDiv contains a section for one word
  //    var wordDivs = doc.querySelectorAll('#primary > div > div');
  //
  //    var words = <Word>[];
  //
  //    for (int i = 0; i < wordDivs.length; i++) {
  //      var furiganaSpan = wordDivs.elementAt(i).querySelector(
  // 'div.concept_light-wrapper.columns.zero-padding >
  // div.concept_light-readings.japanese.japanese_gothic > div >
  // span.furigana');
  //      var textSpan = wordDivs
  //          .elementAt(i)
  // .querySelector('div.concept_light-wrapper.columns.zero-padding >
  // div.concept_light-readings.japanese.japanese_gothic > div >
  // span.text');
  //
  // var meaningDivs =
  // wordDivs.elementAt(i).getElementsByClassName('meaning-meaning');
  //      final StringBuffer meanings = StringBuffer();
  //      for (var meaningDiv in meaningDivs) {
  //        meanings.write(meaningDiv.text);
  //      }
  //
  //
  //
  //
  // var word = Word(wordFurigana: furiganaSpan?.text ?? '', wordText:
  // textSpan?.text ?? '', meanings: meanings);
  //      words.add(word);
  //    }
  //    return words
  //  }

  Stream<List<dynamic>> fetchAllWordsByKanjis(List<String> kanjis) async* {
    final List<WordType> types = <WordType>[
      WordType.noun,
      WordType.verb,
      WordType.adjective,
    ];

    for (final String kanji in kanjis) {
      for (final WordType type in types) {
        int pageNum = 1;
        Response response = await client.get(
          Uri.parse(
            'https://jisho.org/search/$kanji%20%23words%20%'
            '23${wordTypeToString(type)}?page=$pageNum',
          ),
        );
        Document doc = parse(response.body);

        //Each wordDiv contains a section for one word
        List<Element> wordDivs = doc.querySelectorAll('#primary > div > div');

        while (wordDivs.isNotEmpty) {
          for (int i = 0; i < wordDivs.length; i++) {
            final Element? furiganaSpan = wordDivs
                .elementAt(i)
                .querySelector(
                  'div.concept_light-wrapper.columns.zero-padding > '
                  'div.concept_light-readings.japanese.japanese_gothic '
                  '> div > span.furigana',
                );
            final Element? textSpan = wordDivs
                .elementAt(i)
                .querySelector(
                  'div.concept_light-wrapper.columns.zero-padding > '
                  'div.concept_light-readings.japanese.japanese_gothic '
                  '> div > span.text',
                );

            final List<Element> meaningDivs = wordDivs
                .elementAt(i)
                .getElementsByClassName('meaning-meaning');
            final StringBuffer meanings = StringBuffer();
            for (final Element meaningDiv in meaningDivs) {
              meanings.write(meaningDiv.text);
            }

            final Word word = Word(
              wordFurigana: furiganaSpan?.text ?? '',
              wordText: textSpan?.text ?? '',
              meanings: meanings.toString(),
            );

            yield <dynamic>[kanji, type, word];
          }
          pageNum++;
          response = await client.get(
            Uri.parse(
              'https://jisho.org/search/$kanji%20%23words%20%'
              '23${wordTypeToString(type)}?page=$pageNum',
            ),
          );
          doc = parse(response.body);

          //Each wordDiv contains a section for one word
          wordDivs = doc.querySelectorAll('#primary > div > div');
        }
      }
    }
  }

  //Used for scrapping.
  Stream<List<dynamic>> fetchAllSentencesByKanjis(List<String> kanjis) async* {
    //const alreadyScrappedKanjis = <String>['一','二'];
    const String mainCollc = 'wordSentences';
    final FirebaseFirestore firebase = FirebaseFirestore.instance;
    for (final String kanji in kanjis) {
      final DocumentReference<Map<String, dynamic>> ref = firebase
          .collection(mainCollc)
          .doc(kanji);
      final DocumentSnapshot<Map<String, dynamic>> snap = await ref.get();
      final bool completed =
          snap.data() != null && snap.data()!.containsKey('length');

      if (completed) continue;

      debugPrint('Deleting $kanji');
      await ref.delete();

      await ref.set(<String, dynamic>{'kanji': kanji});
      //if(alreadyScrappedKanjis.contains(kanji)) continue;
      //get the html from
      int pageNum = 1;
      Response response = await client.get(
        Uri.parse(
          'https://jisho.org/search/$kanji%20%23sentences?page=$pageNum',
        ),
      );
      Document doc = parse(response.body);

      int sentenceCount = 0;
      int index = 0;

      // from element we can fetch tokens in a Japanese sentence, each
      // element contains all the tokens of one Japanese sentence
      List<Element> elements = doc.querySelectorAll(
        '#secondary > div > ul > li',
      );

      List<Element> engEles = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > div > '
        'span.english',
      );

      // the reason we are getting uls is because ul.text contains the
      // full Japanese sentence with punctuations,
      // however it contains both furigana and kanji in its text so we
      // will get rid of them in the end by excluding all
      //the furigana we fetched from elements
      List<Element> uls = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > ul',
      );
      while (elements.isNotEmpty) {
        for (final Element ele in elements) {
          int childIndex = 1;
          final List<Token> tokens = <Token>[];
          while (true) {
            Element? element = ele.querySelector(
              'div.sentence_content > ul > li:nth-child($childIndex) > '
              'span.unlinked',
            );
            final Element? nextNextElement = ele.querySelector(
              'div.sentence_content > ul > '
              'li:nth-child(${childIndex + 2}) > span.unlinked',
            );
            final Element? nextElement = ele.querySelector(
              'div.sentence_content > ul > '
              'li:nth-child(${childIndex + 1}) > span.unlinked',
            );

            if (element == null &&
                nextElement == null &&
                nextNextElement == null) {
              break;
            }
            if (element == null) {
              childIndex++;
              continue;
            }
            final String japText = element.text;

            element = ele.querySelector(
              'div.sentence_content > ul > li:nth-child($childIndex) > '
              'span.furigana',
            );

            if (element == null) {
              tokens.add(Token(text: japText));
            } else {
              final String furigana = element.text;
              tokens.add(Token(text: japText, furigana: furigana));
            }
            childIndex++;
          }

          String japSentence = uls[index].text;

          for (final Token token in tokens) {
            if (token.furigana == null) continue;
            japSentence = japSentence.replaceAll(token.furigana!, '');
          }

          sentenceCount++;

          debugPrint(
            '$kanji $sentenceCount: ${japSentence.trim()} '
            '${japSentence.trim().hashCode}',
          );
          final Sentence sentence = Sentence(
            kanji: kanji,
            tokens: tokens,
            text: japSentence.trim(),
            englishText: engEles[index].text,
          );

          await ref
              .collection('sentences')
              .doc(sentence.text.hashCode.toString())
              .set(<String, dynamic>{
                'text': sentence.text,
                'englishText': sentence.englishText,
                'tokens': sentence.tokens
                    .map((Token token) => token.toMap())
                    .toList(),
              });

          yield <dynamic>[kanji, sentence];

          index++;
        }

        pageNum++;
        response = await client.get(
          Uri.parse(
            'https://jisho.org/search/$kanji%20%23sentences?page='
            '$pageNum',
          ),
        );
        doc = parse(response.body);

        index = 0;

        // from element we can fetch tokens in a Japanese sentence,
        // each element contains all the tokens of one Japanese
        // sentence
        elements = doc.querySelectorAll('#secondary > div > ul > li');

        engEles = doc.querySelectorAll(
          '#secondary > div > ul > li > div.sentence_content > div > '
          'span.english',
        );

        uls = doc.querySelectorAll(
          '#secondary > div > ul > li > div.sentence_content > ul',
        );
      }
      debugPrint('$kanji has $sentenceCount sentences fetched.');
      await ref.set(<String, dynamic>{
        'length': sentenceCount,
      }, SetOptions(merge: true));
    }
  }

  @Deprecated('Used for scrapping')
  Future<List<Sentence>> fetchAllSentencesByKanjisAsync(
    List<String> kanjis,
  ) async {
    //const alreadyScrappedKanjis = <String>['一','二'];
    final List<Sentence> sentences = <Sentence>[];
    for (final String kanji in kanjis) {
      debugPrint('now fetching for $kanji');
      //if(alreadyScrappedKanjis.contains(kanji)) continue;
      //get the html from
      int pageNum = 1;
      Response response = await client.get(
        Uri.parse(
          'https://jisho.org/search/$kanji%20%23sentences?page=$pageNum',
        ),
      );
      Document doc = parse(response.body);

      int sentenceCount = 0;
      int index = 0;

      // from element we can fetch tokens in a Japanese sentence, each
      // element contains all the tokens of one Japanese sentence
      List<Element> elements = doc.querySelectorAll(
        '#secondary > div > ul > li',
      );

      List<Element> engEles = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > div > '
        'span.english',
      );

      // the reason we are getting uls is because ul.text contains the
      // full Japanese sentence with punctuations,
      // however it contains both furigana and kanji in its text so we
      // will get rid of them in the end by excluding all
      //the furigana we fetched from elements
      List<Element> uls = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > ul',
      );
      while (elements.isNotEmpty && sentenceCount < 240) {
        for (final Element ele in elements) {
          int childIndex = 1;
          final List<Token> tokens = <Token>[];
          while (true) {
            Element? element = ele.querySelector(
              'div.sentence_content > ul > li:nth-child($childIndex) > '
              'span.unlinked',
            );
            final Element? nextNextElement = ele.querySelector(
              'div.sentence_content > ul > '
              'li:nth-child(${childIndex + 2}) > span.unlinked',
            );
            final Element? nextElement = ele.querySelector(
              'div.sentence_content > ul > '
              'li:nth-child(${childIndex + 1}) > span.unlinked',
            );

            if (element == null &&
                nextElement == null &&
                nextNextElement == null) {
              break;
            }
            if (element == null) {
              childIndex++;
              continue;
            }
            final String japText = element.text;

            element = ele.querySelector(
              'div.sentence_content > ul > li:nth-child($childIndex) > '
              'span.furigana',
            );

            if (element == null) {
              tokens.add(Token(text: japText));
            } else {
              final String furigana = element.text;
              tokens.add(Token(text: japText, furigana: furigana));
            }
            childIndex++;
          }

          String japSentence = uls[index].text;

          for (final Token token in tokens) {
            if (token.furigana == null) continue;
            japSentence = japSentence.replaceAll(token.furigana!, '');
          }

          debugPrint('$kanji $sentenceCount: ${japSentence.trim()}');
          final Sentence sentence = Sentence(
            kanji: kanji,
            tokens: tokens,
            text: japSentence.trim(),
            englishText: engEles[index].text,
          );
          sentences.add(sentence);
          sentenceCount++;

          index++;
        }

        pageNum++;
        response = await client.get(
          Uri.parse(
            'https://jisho.org/search/$kanji%20%23sentences?page='
            '$pageNum',
          ),
        );
        doc = parse(response.body);

        index = 0;

        // from element we can fetch tokens in a Japanese sentence,
        // each element contains all the tokens of one Japanese
        // sentence
        elements = doc.querySelectorAll('#secondary > div > ul > li');

        engEles = doc.querySelectorAll(
          '#secondary > div > ul > li > div.sentence_content > div > '
          'span.english',
        );

        uls = doc.querySelectorAll(
          '#secondary > div > ul > li > div.sentence_content > ul',
        );
      }
      debugPrint('$kanji has ${sentenceCount + 1} sentences fetched.');
    }
    return sentences;
  }

  //Used for scrapping.
  Stream<Sentence?> fetchAllSentencesByKanji(String kanji) async* {
    //get the html from
    int pageNum = 1;
    final Client c = Client();
    Response response = await c.get(
      Uri.parse('https://jisho.org/search/$kanji%20%23sentences?page=$pageNum'),
    );
    Document doc = parse(response.body);

    int index = 0;

    // from element we can fetch tokens in a Japanese sentence, each
    // element contains all the tokens of one Japanese sentence
    List<Element> elements = doc.querySelectorAll('#secondary > div > ul > li');

    List<Element> engEles = doc.querySelectorAll(
      '#secondary > div > ul > li > div.sentence_content > div > '
      'span.english',
    );

    // the reason we are getting uls is because ul.text contains the full
    // Japanese sentence with punctuations,
    // however it contains both furigana and kanji in its text so we will
    // get rid of them in the end by excluding all
    //the furigana we fetched from elements
    List<Element> uls = doc.querySelectorAll(
      '#secondary > div > ul > li > div.sentence_content > ul',
    );
    while (elements.isNotEmpty) {
      for (final Element ele in elements) {
        int childIndex = 1;
        final List<Token> tokens = <Token>[];
        while (true) {
          Element? element = ele.querySelector(
            'div.sentence_content > ul > li:nth-child($childIndex) > '
            'span.unlinked',
          );
          final Element? nextNextElement = ele.querySelector(
            'div.sentence_content > ul > '
            'li:nth-child(${childIndex + 2}) > span.unlinked',
          );
          final Element? nextElement = ele.querySelector(
            'div.sentence_content > ul > '
            'li:nth-child(${childIndex + 1}) > span.unlinked',
          );

          if (element == null &&
              nextElement == null &&
              nextNextElement == null) {
            break;
          }
          if (element == null) {
            childIndex++;
            continue;
          }
          final String japText = element.text;

          element = ele.querySelector(
            'div.sentence_content > ul > li:nth-child($childIndex) > '
            'span.furigana',
          );

          if (element == null) {
            tokens.add(Token(text: japText));
          } else {
            final String furigana = element.text;
            tokens.add(Token(text: japText, furigana: furigana));
          }
          childIndex++;
        }

        //debugPrint(uls[index].text);

        String japSentence = uls[index].text;

        for (final Token token in tokens) {
          if (token.furigana == null) continue;
          japSentence = japSentence.replaceAll(token.furigana!, '');
        }

        final Sentence sentence = Sentence(
          kanji: kanji,
          tokens: tokens,
          text: japSentence.trim(),
          englishText: engEles[index].text,
        );
        yield sentence;

        index++;
      }

      pageNum++;
      response = await c.get(
        Uri.parse(
          'https://jisho.org/search/$kanji%20%23sentences?page=$pageNum',
        ),
      );
      doc = parse(response.body);

      index = 0;

      // from element we can fetch tokens in a Japanese sentence, each
      // element contains all the tokens of one Japanese sentence
      elements = doc.querySelectorAll('#secondary > div > ul > li');

      engEles = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > div > '
        'span.english',
      );

      uls = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > ul',
      );
    }
    c.close();
    return;
  }

  @Deprecated('Used for scrapping')
  Future<List<Sentence>> fetchAllSentencesByKanjiAsync(String kanji) async {
    //get the html from
    final List<Sentence> sentences = <Sentence>[];
    int pageNum = 1;
    Response response = await client.get(
      Uri.parse('https://jisho.org/search/$kanji%20%23sentences?page=$pageNum'),
    );
    Document doc = parse(response.body);

    int index = 0;

    // from element we can fetch tokens in a Japanese sentence, each
    // element contains all the tokens of one Japanese sentence
    List<Element> elements = doc.querySelectorAll('#secondary > div > ul > li');

    List<Element> engEles = doc.querySelectorAll(
      '#secondary > div > ul > li > div.sentence_content > div > '
      'span.english',
    );

    // the reason we are getting uls is because ul.text contains the full
    // Japanese sentence with punctuations,
    // however it contains both furigana and kanji in its text so we will
    // get rid of them in the end by excluding all
    //the furigana we fetched from elements
    List<Element> uls = doc.querySelectorAll(
      '#secondary > div > ul > li > div.sentence_content > ul',
    );
    while (elements.isNotEmpty) {
      for (final Element ele in elements) {
        int childIndex = 1;
        final List<Token> tokens = <Token>[];
        while (true) {
          Element? element = ele.querySelector(
            'div.sentence_content > ul > li:nth-child($childIndex) > '
            'span.unlinked',
          );
          final Element? nextNextElement = ele.querySelector(
            'div.sentence_content > ul > '
            'li:nth-child(${childIndex + 2}) > span.unlinked',
          );
          final Element? nextElement = ele.querySelector(
            'div.sentence_content > ul > '
            'li:nth-child(${childIndex + 1}) > span.unlinked',
          );

          if (element == null &&
              nextElement == null &&
              nextNextElement == null) {
            break;
          }
          if (element == null) {
            childIndex++;
            continue;
          }
          final String japText = element.text;

          element = ele.querySelector(
            'div.sentence_content > ul > li:nth-child($childIndex) > '
            'span.furigana',
          );

          if (element == null) {
            tokens.add(Token(text: japText));
          } else {
            final String furigana = element.text;
            //debugPrint(japText);
            tokens.add(Token(text: japText, furigana: furigana));
          }
          childIndex++;
        }

        //debugPrint(uls[index].text);

        String japSentence = uls[index].text;

        for (final Token token in tokens) {
          if (token.furigana == null) continue;
          japSentence = japSentence.replaceAll(token.furigana!, '');
        }

        final Sentence sentence = Sentence(
          kanji: kanji,
          tokens: tokens,
          text: japSentence.trim(),
          englishText: engEles[index].text,
        );

        debugPrint(sentence.text);
        sentences.add(sentence);

        index++;
      }

      pageNum++;
      response = await client.get(
        Uri.parse(
          'https://jisho.org/search/$kanji%20%23sentences?page=$pageNum',
        ),
      );
      doc = parse(response.body);

      index = 0;

      // from element we can fetch tokens in a Japanese sentence, each
      // element contains all the tokens of one Japanese sentence
      elements = doc.querySelectorAll('#secondary > div > ul > li');

      engEles = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > div > '
        'span.english',
      );

      uls = doc.querySelectorAll(
        '#secondary > div > ul > li > div.sentence_content > ul',
      );
    }

    debugPrint('the length of sentences is ${sentences.length}');
    return sentences;
  }

  JLPTLevel? _nextLevel(JLPTLevel jlpt) {
    switch (jlpt) {
      case JLPTLevel.n5:
        return JLPTLevel.n4;
      case JLPTLevel.n4:
        return JLPTLevel.n3;
      case JLPTLevel.n3:
        return JLPTLevel.n2;
      case JLPTLevel.n2:
        return JLPTLevel.n1;
      case JLPTLevel.n1:
        return null;
    }
  }

  String _jlptLevelToSearchString(JLPTLevel jlptLevel) {
    switch (jlptLevel) {
      case JLPTLevel.n1:
        return 'jlpt-n1';
      case JLPTLevel.n2:
        return 'jlpt-n2';
      case JLPTLevel.n3:
        return 'jlpt-n3';
      case JLPTLevel.n4:
        return 'jlpt-n4';
      case JLPTLevel.n5:
        return 'jlpt-n5';
    }
  }

  Stream<Kanji?> fetchKanjisByJLPTLevel(JLPTLevel? jlptLevel) async* {
    // var url =
    // Uri.encodeFull('https://jisho.org/search/${_jlptLevelToSearchString(jlptLevel
    // ?? JLPTLevel.n1)} #kanji');
    int pageNum = 1;
    Uri url = Uri.parse(
      'https://jisho.org/search/%'
      '23${_jlptLevelToSearchString(jlptLevel ?? JLPTLevel.n1)}%20%'
      '23kanji?page=1',
    );
    Response response = await client.get(url);
    Document doc = parse(response.body);

    debugPrint(
      'hi there jplt is '
      '${_jlptLevelToSearchString(jlptLevel ?? JLPTLevel.n1)}',
    );
    List<Element> allKanjiEles = doc.querySelectorAll(
      '#secondary > div > div > div > div.literal_block > span > a',
    );

    int index = 1;
    while (jlptLevel != null) {
      final String searchLevel = _jlptLevelToSearchString(jlptLevel);
      pageNum = 1;
      url = Uri.parse(
        'https://jisho.org/search/%'
        '23$searchLevel%20%'
        '23kanji?page=$pageNum',
      );
      response = await client.get(url);
      doc = parse(response.body);
      allKanjiEles = doc.querySelectorAll(
        '#secondary > div > div > div > div.literal_block > span > a',
      );
      while (allKanjiEles.isNotEmpty) {
        //debugPrint('end the length is ${allKanjiEles.length}');
        final List<String> kanjiStrs = <String>[];
        for (final Element ele in allKanjiEles) {
          kanjiStrs.add(ele.text);
        }
        for (final String value in kanjiStrs) {
          debugPrint(value);
        }
        for (final String kanjiStr in kanjiStrs) {
          final Kanji kanji = await fetchKanjiInfo(kanjiStr);
          debugPrint(kanji.kanji);
          await firebaseApiProvider.uploadKanji(kanji);
          yield kanji;
          debugPrint('total kanji count:$index');
          index++;
        }
        pageNum++;
        url = Uri.parse(
          'https://jisho.org/search/%'
          '23$searchLevel%20%'
          '23kanji?page=$pageNum',
        );
        response = await client.get(url);
        doc = parse(response.body);
        allKanjiEles = doc.querySelectorAll(
          '#secondary > div > div > div > div.literal_block > span > a',
        );
      }
      jlptLevel = _nextLevel(jlptLevel);
      debugPrint(_jlptLevelToSearchString(jlptLevel ?? JLPTLevel.n1));
    }
    yield null;
  }

  Stream<Kanji?> fetchKanjisByGrade(int grade) async* {
    // var url =
    // Uri.encodeFull('https://jisho.org/search/${_jlptLevelToSearchString(jlptLevel
    // ?? JLPTLevel.n1)} #kanji');
    int pageNum = 1;
    Uri url = Uri.parse(
      'https://jisho.org/search/%23grade%3A$grade%20%23kanji?page=1',
    );
    Response response = await client.get(url);
    Document doc = parse(response.body);

    List<Element> allKanjiEles = doc.querySelectorAll(
      '#secondary > div > div > div > div.literal_block > span > a',
    );

    int index = 1;
    while (grade >= 1) {
      pageNum = 1;
      url = Uri.parse(
        'https://jisho.org/search/%23grade%3A$grade%20%23kanji?page='
        '$pageNum',
      );
      response = await client.get(url);
      doc = parse(response.body);
      allKanjiEles = doc.querySelectorAll(
        '#secondary > div > div > div > div.literal_block > span > a',
      );
      while (allKanjiEles.isNotEmpty) {
        //debugPrint('end the length is ${allKanjiEles.length}');
        final List<String> kanjiStrs = <String>[];
        for (final Element ele in allKanjiEles) {
          kanjiStrs.add(ele.text);
        }
        for (final String value in kanjiStrs) {
          debugPrint(value);
        }
        for (final String kanjiStr in kanjiStrs) {
          if (!(await firebaseApiProvider.firestore
                  .collection('kanjis')
                  .doc(kanjiStr)
                  .get())
              .exists) {
            final Kanji kanji = await fetchKanjiInfo(kanjiStr);
            debugPrint(kanji.kanji);
            await firebaseApiProvider.uploadKanji(kanji);
            await DBProvider.db.addKanji(kanji);
            yield kanji;
            debugPrint('grade right now $grade');
            debugPrint('total kanji count:$index');
            index++;
          }
        }
        pageNum++;
        url = Uri.parse(
          'https://jisho.org/search/%23grade%3A$grade%20%23kanji?page='
          '$pageNum',
        );
        response = await client.get(url);
        doc = parse(response.body);
        allKanjiEles = doc.querySelectorAll(
          '#secondary > div > div > div > div.literal_block > span > a',
        );
      }
      grade--;
    }
    yield null;
  }

  //'Used for scrapping'
  Future<Kanji> fetchKanjiInfo(String kanji) async {
    final Uri url = Uri.parse('https://jisho.org/search/$kanji%20%23kanji');
    final Response response = await client.get(url);
    final Document doc = parse(response.body);

    final Element? strokesStrEle = doc
        .getElementsByClassName('kanji-details__stroke_count')
        .single
        .querySelector('strong');

    if (strokesStrEle == null) {
      throw FormatException('No kanji entry for $kanji');
    }

    final List<Element> allPartsEles = doc
        .getElementsByClassName('dictionary_entry on_yomi')
        .elementAt(1)
        .querySelectorAll('dd > a');
    final Element? meaningDiv = doc.querySelector(
      '#result_area > div > div:nth-child(1) > '
      'div.small-12.large-10.columns > div > '
      'div.small-12.large-7.columns.kanji-details__main > '
      'div.kanji-details__main-meanings',
    );
    final List<Element> kunyomiEles = doc.querySelectorAll(
      '#result_area > div > div:nth-child(1) > '
      'div.small-12.large-10.columns > div > '
      'div.small-12.large-7.columns.kanji-details__main > '
      'div.kanji-details__main-readings > dl.dictionary_entry.kun_yomi '
      '> dd > a',
    );
    final List<Element> onyomiEles = doc.querySelectorAll(
      '#result_area > div > div:nth-child(1) > '
      'div.small-12.large-10.columns > div > '
      'div.small-12.large-7.columns.kanji-details__main > '
      'div.kanji-details__main-readings > dl.dictionary_entry.on_yomi > '
      'dd > a',
    );
    final Element? gradeStrEle = doc.querySelector(
      '#result_area > div > div:nth-child(1) > '
      'div.small-12.large-10.columns > div > '
      'div.small-12.large-5.columns > div > div.grade > strong',
    );
    final Element? jlptStrEle = doc.querySelector(
      '#result_area > div > div:nth-child(1) > '
      'div.small-12.large-10.columns > div > '
      'div.small-12.large-5.columns > div > div.jlpt > strong',
    );
    final Element? frequencyStrEle = doc.querySelector(
      '#result_area > div > div:nth-child(1) > '
      'div.small-12.large-10.columns > div > '
      'div.small-12.large-5.columns > div > div.frequency > strong',
    );

    final List<Word> onyomiWords = <Word>[];
    final List<Word> kunyomiWords = <Word>[];

    // if the there are two wordsDivs, than the kanji has both onyomi and
    // kunyomi words, onyomi came first
    final List<Element> wordsDivs = doc.getElementsByClassName(
      'small-12 large-6 columns',
    );
    if (wordsDivs.length == 2) {
      final List<Element> onyomiLis = wordsDivs
          .elementAt(0)
          .querySelectorAll('ul > li');

      //sample onyomiLi.text:
      //後日
      //【ゴジツ】
      //in the future, another day, later
      for (final Element onyomiLi in onyomiLis) {
        final String str = onyomiLi.text;
        final List<String> subStrs = str.split('\n');
        String furiganaStr = subStrs[2].trim();
        furiganaStr = furiganaStr.substring(1, furiganaStr.length - 1);
        onyomiWords.add(
          Word(
            wordText: subStrs[1].trim(),
            wordFurigana: furiganaStr,
            meanings: subStrs[3].trim(),
          ),
        );
      }

      final List<Element> kunyomiLis = wordsDivs
          .elementAt(1)
          .querySelectorAll('ul > li');
      for (final Element kunyomiLi in kunyomiLis) {
        final String str = kunyomiLi.text;
        final List<String> subStrs = str.split('\n');
        String furiganaStr = subStrs[2].trim();
        furiganaStr = furiganaStr.substring(1, furiganaStr.length - 1);
        kunyomiWords.add(
          Word(
            wordText: subStrs[1].trim(),
            wordFurigana: furiganaStr,
            meanings: subStrs[3].trim(),
          ),
        );
      }
    } else if (wordsDivs.isNotEmpty) {
      final List<Element> yomiLis = wordsDivs.single.querySelectorAll(
        'ul > li',
      );
      final List<Word> words = <Word>[];
      for (final Element yomiLi in yomiLis) {
        final String str = yomiLi.text;
        final List<String> subStrs = str.split('\n');
        String furiganaStr = subStrs[2].trim();
        furiganaStr = furiganaStr.substring(1, furiganaStr.length - 1);
        words.add(
          Word(
            wordText: subStrs[1].trim(),
            wordFurigana: furiganaStr,
            meanings: subStrs[3].trim(),
          ),
        );
      }
      if ((wordsDivs.single.querySelector('h2')?.text ?? '').startsWith('On')) {
        onyomiWords.addAll(words);
      } else {
        kunyomiWords.addAll(words);
      }
    }

    final int strokes = getNumberFromStr(strokesStrEle.text);

    final List<String> parts = <String>[];
    for (final Element ele in allPartsEles) {
      parts.add(ele.text);
    }

    final String meaning = meaningDiv?.text.trim() ?? '';

    final List<String> kunyomi = <String>[];
    for (final Element kunyomiEle in kunyomiEles) {
      kunyomi.add(kunyomiEle.text);
    }

    final List<String> onyomi = <String>[];
    for (final Element onyomiEle in onyomiEles) {
      onyomi.add(onyomiEle.text);
    }

    int grade;
    int jlpt;
    int frequency;
    if (gradeStrEle == null) {
      grade = 0;
    } else {
      grade = getGradeFromString(gradeStrEle.text.trim());
    }

    if (jlptStrEle == null) {
      jlpt = 0;
    } else {
      jlpt = getJLPTFromString(jlptStrEle.text);
    }

    if (frequencyStrEle == null) {
      frequency = 0;
    } else {
      frequency = int.tryParse(frequencyStrEle.text) ?? 0;
    }

    return Kanji(
      kanji: kanji,
      meaning: meaning,
      strokes: strokes,
      jlpt: jlpt,
      grade: grade,
      frequency: frequency,
      onyomi: onyomi,
      kunyomi: kunyomi,
      parts: parts,
      onyomiWords: onyomiWords,
      kunyomiWords: kunyomiWords,
    );
  }

  ///sample str: N2
  int getJLPTFromString(String str) {
    return int.tryParse(str[1]) ?? 0;
  }

  ///sample str: grade 1
  int getGradeFromString(String str) {
    // if the string's length is greater than 0, than the kanji is taught
    // in junior high
    if (str.length > 7) {
      return 0;
    }
    return int.tryParse(str[6]) ?? 0;
  }

  int getNumberFromStr(String str) {
    final RegExp regExp = RegExp(r'\b(?<!\.)\d+(?!\.)\b');
    final String numberStr = regExp.firstMatch(str)?.group(0) ?? '';
    return int.tryParse(numberStr) ?? 0;
  }
}

final JishoApiProvider jishoApiProvider = JishoApiProvider();
