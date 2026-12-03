import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kanji_dictionary/bloc/incorrect_question_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/quiz_bloc.dart';
import 'package:kanji_dictionary/models/kanji_list.dart';
import 'package:kanji_dictionary/models/quiz.dart';
import 'package:kanji_dictionary/models/quiz_result.dart';
import 'package:kanji_dictionary/resource/constants.dart';
import 'package:kanji_dictionary/ui/quiz_pages/components/correct_question_list_tile.dart';
import 'package:kanji_dictionary/ui/quiz_pages/components/incorrect_question_list_tile.dart';
import 'package:material_ui/material_ui.dart';

class QuizDetailPage extends StatefulWidget {
  QuizDetailPage({
    super.key,
    this.kanjiList,
    this.kanjis,
    this.jlpt,
    this.jlptAmount,
  }) : assert(
         (kanjiList != null && kanjiList.kanjiStrs.isNotEmpty) ||
             (kanjis != null && kanjis.isNotEmpty) ||
             jlpt != null,
         'A quiz needs a nonempty list of kanji or a JLPT level.',
       ),
       assert(
         (jlpt != null && jlptAmount != null) || jlpt == null,
         'JLPT quizzes need a question count.',
       );

  final List<Kanji>? kanjis;
  final KanjiList? kanjiList;
  final int? jlpt;
  final int? jlptAmount;

  @override
  _QuizDetailPageState createState() => _QuizDetailPageState();
}

class _QuizDetailPageState extends State<QuizDetailPage> {
  final ConfettiController confettiController = ConfettiController(
    duration: const Duration(seconds: 6),
  );
  final ScrollController scrollController = ScrollController();
  final QuizBloc quizBloc = QuizBloc();
  bool showShadow = false;

  int currentIndex = 0;
  late int total;

  bool showResult = false;
  bool confettiPlayed = false;
  QuizResult? quizResult;

  @override
  void initState() {
    super.initState();

    List<Kanji> kanjis = <Kanji>[];
    if (widget.kanjis != null) {
      kanjis = widget.kanjis!;
      quizBloc.generateQuiz(kanjis);
    } else if (widget.kanjiList != null) {
      for (final String kanjiString in widget.kanjiList!.kanjiStrs) {
        kanjis.add(KanjiBloc.instance.allKanjisMap[kanjiString]!);
      }
      quizBloc.generateQuiz(kanjis);
    } else {
      kanjis = quizBloc.generateQuizFromJLPT(
        widget.jlpt!,
        amount: widget.jlptAmount!,
      );
    }

    total = kanjis.length;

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
    quizBloc.dispose();
    scrollController.dispose();
    confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((Duration context) {
      if (showResult &&
          (quizResult?.percentage ?? 0) >= 90 &&
          confettiPlayed == false) {
        confettiController.play();
        confettiPlayed = true;
      }
    });

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        elevation: showShadow ? 8 : 0,
        actions: <Widget>[
          StreamBuilder<Quiz>(
            stream: quizBloc.quiz,
            builder: (_, AsyncSnapshot<Quiz> snapshot) {
              if (snapshot.hasData) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: Text(
                      '$currentIndex/${snapshot.data!.questionsCount}',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                );
              }
              return Container();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0),
          child: StreamBuilder<Quiz>(
            stream: quizBloc.quiz,
            builder: (_, AsyncSnapshot<Quiz> snapshot) {
              if (snapshot.hasData) {
                return showResult
                    ? Container()
                    : Stack(
                        children: <Widget>[
                          LinearProgressIndicator(
                            value: currentIndex / snapshot.data!.questionsCount,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.blueGrey,
                            ),
                            backgroundColor: Colors.grey,
                          ),
                        ],
                      );
              }
              return const Stack(
                children: <Widget>[
                  LinearProgressIndicator(
                    value: 0,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blueGrey),
                    backgroundColor: Colors.grey,
                  ),
                ],
              );
            },
          ),
        ),
      ),
      body: showResult ? buildResultView() : buildQuizView(),
    );
  }

  Widget buildResultView() {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: <Widget>[
          ListView(
            controller: scrollController,
            children: <Widget>[
              SizedBox(
                height: 220,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        '${quizResult!.percentage.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 96,
                        ),
                      ),
                      Icon(
                        getCharm(quizResult!.percentage),
                        color: Colors.white,
                        size: 90,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      FontAwesomeIcons.timesCircle,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Incorrect: ${quizResult!.totalIncorrect}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      FontAwesomeIcons.checkCircle,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Correct: ${quizResult!.totalCorrect}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
              ...quizResult!.incorrectQuestions.map(
                (Question question) =>
                    IncorrectQuestionListTile(question: question),
              ),
              ...quizResult!.correctQuestions.map(
                (Question question) =>
                    CorrectQuestionListTile(question: question),
              ),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: confettiController,
              blastDirection: pi / 2,
              maxBlastForce: 5, // set a lower max blast force
              minBlastForce: 2, // set a lower min blast force
              emissionFrequency: 0.05,
              numberOfParticles: 50, // a lot of particles at once
              gravity: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildQuizView() {
    return StreamBuilder<Quiz>(
      stream: quizBloc.quiz,
      builder: (_, AsyncSnapshot<Quiz> snapshot) {
        if (snapshot.hasData) {
          final Quiz quiz = snapshot.data!;

          return SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Flex(
              mainAxisSize: MainAxisSize.min,
              direction: Axis.vertical,
              children: <Widget>[
                Flexible(
                  flex: 2,
                  child: Center(
                    child: Flex(
                      direction: Axis.vertical,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              quiz.currentQuestion.targetedKanji.kanji,
                              style: TextStyle(
                                fontSize: 128,
                                color: Colors.white,
                                fontFamily: Fonts.kazei,
                              ),
                            ),
                            Text(
                              quiz.currentQuestion.targetedKanji.kanji,
                              style: TextStyle(
                                fontSize: 128,
                                color: Colors.white,
                                fontFamily: Fonts.ming,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (quiz.currentQuestion.questionType ==
                        QuestionType.kanjiToMeaning ||
                    quiz.currentQuestion.questionType ==
                        QuestionType.kanjiToHiragana)
                  Flexible(
                    flex: 4,
                    child: ListView(
                      physics: const NeverScrollableScrollPhysics(),
                      children: List<Widget>.generate(
                        quiz.currentQuestion.choices.length,
                        (int index) {
                          return Padding(
                            padding: const EdgeInsets.all(12),
                            child: Material(
                              elevation: 4,
                              child: Ink(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      currentIndex++;
                                      if (quiz.submitAnswer(index) == false) {
                                        showResult = true;
                                        quizResult = quiz.getQuizResult();
                                        iqBloc.addIncorrectQuestions(
                                          quizResult!.incorrectQuestions,
                                        );
                                      }
                                    });
                                  },
                                  child: SizedBox(
                                    height: 72,
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Text(
                                          quiz.currentQuestion.choices[index],
                                          style: const TextStyle(fontSize: 18),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                if (quiz.currentQuestion.questionType ==
                    QuestionType.kanjiToKatakana)
                  Flexible(
                    flex: 4,
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 640,
                        maxHeight: 640,
                      ),
                      child: GridView.count(
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        childAspectRatio: 1,
                        children: List<Widget>.generate(
                          quiz.currentQuestion.choices.length,
                          (int index) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Material(
                                elevation: 4,
                                child: Ink(
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        currentIndex++;
                                        if (quiz.submitAnswer(index) == false) {
                                          showResult = true;
                                          quizResult = quiz.getQuizResult();
                                          iqBloc.addIncorrectQuestions(
                                            quizResult!.incorrectQuestions,
                                          );
                                        }
                                      });
                                    },
                                    child: Center(
                                      child: Text(
                                        quiz.currentQuestion.choices[index],
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  IconData getCharm(double percentage) {
    if (percentage == 100) {
      return FontAwesomeIcons.award;
    } else if (percentage >= 95) {
      return FontAwesomeIcons.badgeCheck;
    } else if (percentage >= 90) {
      return FontAwesomeIcons.certificate;
    } else if (percentage >= 80) {
      return FontAwesomeIcons.dragon;
    } else {
      return FontAwesomeIcons.bookReader;
    }
  }
}
