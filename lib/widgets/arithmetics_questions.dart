import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/app_state.dart';
import 'package:klearn/model/arithmetic_answer.dart';
import 'package:flutter/material.dart';
import 'package:klearn/model/arithmetic_question.dart';
import 'package:klearn/model/arithmetic_test_settings.dart';
import 'package:klearn/model/test_model.dart';
import 'package:klearn/model/test_settings.dart';
import 'package:klearn/screens/arithmetics_summary_page.dart';
import 'package:klearn/utils/localization.dart';
import 'package:klearn/utils/responsive.dart';
// import 'package:klearn/widgets/count_down_timer.dart';
import 'package:klearn/widgets/number_button.dart';

class ArithmeticsQuestions extends ConsumerStatefulWidget {
  final ArithmeticTestSettings? settings;
  ArithmeticsQuestions({this.settings});
  @override
  _ArithmeticsQuestionsState createState() =>
      _ArithmeticsQuestionsState(settings: settings);
}

class _ArithmeticsQuestionsState extends ConsumerState<ArithmeticsQuestions> {
  final ArithmeticTestSettings? settings;
  late TestModel _testModel;
  ArithmeticQuestion? _currentQuestion;
  late ArithmeticAnswer _currentAnswer;
  _ArithmeticsQuestionsState({this.settings}) {
    if (settings != null) {
      _testModel = TestModel(id: 1, settings: settings as TestSettings);
      _currentQuestion = _testModel.getNextQuestion() as ArithmeticQuestion?;
    } else {
      throw Exception('Settings cannot be null');
    }
    _currentAnswer = ArithmeticAnswer(answer: 0);
  }

  Widget _buildButtonColumn(
      Color color, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            Container(
              margin: const EdgeInsets.only(top: 8),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void updateAnswer({String? text}) {
    if (text == null) return;
    int newAnswer = _currentAnswer.answer;
    switch (text) {
      case '<':
        newAnswer = (newAnswer / 10).floor();
        break;
      case '-':
        newAnswer *= -1;
        break;
      default:
        newAnswer *= 10;
        newAnswer += int.parse(text);
    }
    setState(() {
      _currentAnswer.answer = newAnswer;
    });
  }

  void goNext() {
    _testModel.addAnswerSummary(answer: _currentAnswer);
    final question = _testModel.getNextQuestion();
    if (question != null)
      setState(() {
        _currentQuestion = question as ArithmeticQuestion?;
        _currentAnswer =
            (_testModel.summary.length > _testModel.currentQuestion - 1)
                ? _testModel.summary[_testModel.currentQuestion - 1].answer as ArithmeticAnswer
                : ArithmeticAnswer(answer: 0);
      });
    else
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => ArithmeticsSummaryPage(
                  summary: _testModel.summary,
                )),
      );
    // Scaffold.of(context)
    //     .showSnackBar(SnackBar(content: Text('No more Questions')));
  }

  void goBack() {
    _testModel.addAnswerSummary(answer: _currentAnswer);
    final question = _testModel.getPreviousQuestion();
    if (question != null)
      setState(() {
        _currentQuestion = question as ArithmeticQuestion?;
        _currentAnswer =
            _testModel.summary[_testModel.currentQuestion - 1].answer as ArithmeticAnswer;
      });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final translator = ref.tr;
    var padding = Responsive.getValue(context, 16.0, 18.0, 32.0);
    var fontSize = Responsive.getValue(context, 18.0, 24.0, 32.0);
    Color color = Theme.of(context).primaryColor;
    Widget titleSection = Container(
      padding: EdgeInsets.only(bottom: padding),
      child: Directionality(
        textDirection:
            language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${translator(AppStrings.questionLabelShort)}: ${localizeDigitsFor(language, _testModel.currentQuestion.toString())}',
                    style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'LemonMilk'),
                  ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    Widget numberPad = Container(
      padding: EdgeInsets.only(top: padding),
      child: Card(
        margin: EdgeInsets.all(padding),
        child: Column(children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '1')},
                text: localizeDigitsFor(language, '1'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '2')},
                text: localizeDigitsFor(language, '2'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '3')},
                text: localizeDigitsFor(language, '3'),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '4')},
                text: localizeDigitsFor(language, '4'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '5')},
                text: localizeDigitsFor(language, '5'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '6')},
                text: localizeDigitsFor(language, '6'),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '7')},
                text: localizeDigitsFor(language, '7'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '8')},
                text: localizeDigitsFor(language, '8'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '9')},
                text: localizeDigitsFor(language, '9'),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '-')},
                text: '-',
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '0')},
                text: localizeDigitsFor(language, '0'),
              ),
              NumcolButton(
                color: color,
                onPressed: () => {updateAnswer(text: '<')},
                text: '<',
              ),
            ],
          )
        ]),
      ),
    );
    Widget questionSection = Expanded(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(child: child, scale: animation);
        },
        child: Dismissible(
          key: ValueKey<int>(_testModel.currentQuestion),
          confirmDismiss: (direction) {
            if (direction == DismissDirection.endToStart) {
              return Future.value(true);
            } else if (direction == DismissDirection.startToEnd) {
              return Future.value(_testModel.currentQuestion > 1);
            }
            return Future.value(false);
          },
          onDismissed: (direction) {
            if (direction == DismissDirection.endToStart) {
              goNext();
            } else if (direction == DismissDirection.startToEnd) {
              goBack();
            }
          },
          child: QuestionCard(
            key: ValueKey<int>(_testModel.currentQuestion),
            settings: settings,
            question: _currentQuestion,
            answer: _currentAnswer,
            language: language,
          ),
        ),
      ),
    );
    final isLargeTablet = Responsive.getValue(context, false, false, true);
    return isLargeTablet
        ? Container(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: <Widget>[
                titleSection,
                Row(
                  children: [questionSection, numberPad],
                ),

                // isLargeTablet ? null : questionSection,
                // isLargeTablet ? null : numberPad,
                // isLargeTablet
                //     ? Row(
                //         children: [questionSection, numberPad],
                //       )
                //     : null,
                // numberGridPad,
                // bottomSection,
              ],
            ),
          )
        : Container(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: <Widget>[
                titleSection,
                questionSection,
                numberPad,
                // numberGridPad,
                // bottomSection
              ],
            ),
          );
  }
}

class QuestionCard extends StatefulWidget {
  final ArithmeticTestSettings? settings;
  final ArithmeticQuestion? question;
  final ArithmeticAnswer? answer;
  final AppLanguage language;
  QuestionCard(
      {Key? key, this.settings, this.question, this.answer, required this.language})
      : super(key: key);
  @override
  _QuestionCardState createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  @override
  Widget build(BuildContext context) {
    // var cardWidth = Responsive.getValue(context, 250.0, 300.0, 500.0);
    Size screenSize = MediaQuery.of(context).size;
    // var padding = Responsive.getValue(context, 16.0, 18.0, 32.0);
    var fontSize = Responsive.getValue(context, 18.0, 24.0, 32.0);
    var style = TextStyle(
        color: Colors.blueAccent, fontSize: fontSize, fontFamily: 'RobotoMono');

    List<Widget> buildQuestion() {
      if (widget.question == null || widget.settings == null || widget.answer == null) {
        return [];
      }
      final list = <Widget>[];
      for (var i = 0; i < widget.question!.numbers.length; i++) {
        final num = widget.question!.numbers[i];
        var numStr = '$num';
        if (numStr.length < widget.settings!.maxDigits) {
          //pad extra spaces in front of the number
          var spaces = widget.settings!.maxDigits - numStr.length;
          for (var i = 0; i < spaces; i++) {
            numStr = ' ' + numStr;
          }
        }
        if (widget.question!.numbers.length == i + 1) {
          final display = localizeDigitsFor(
              widget.language,
              ' ${ArithmeticQuestion.getOperationString(widget.question!.operation)} $numStr   ');
          list.add(Text(
            display,
            style: style,
            textDirection: widget.language == AppLanguage.arabic
                ? TextDirection.rtl
                : TextDirection.ltr,
          ));
        } else {
          final display =
              localizeDigitsFor(widget.language, '   $numStr   ');
          list.add(Text(
            display,
            style: style,
            textDirection: widget.language == AppLanguage.arabic
                ? TextDirection.rtl
                : TextDirection.ltr,
          ));
        }
      }
      var lineStr = '';
      for (var i = 0; i < widget.settings!.maxDigits + 6; i++) {
        lineStr = '-' + lineStr;
      }
      list.add(Text(lineStr, style: style));

      var numStr = widget.answer!.answer != 0 ? '${widget.answer!.answer}' : '';
      var spaces = widget.settings!.maxDigits - numStr.length;
      for (var i = 0; i < spaces; i++) {
        numStr = ' ' + numStr;
      }
      list.add(Text(
        localizeDigitsFor(widget.language, '   $numStr   '),
        style: style,
        textDirection:
            widget.language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr,
      ));

      list.add(Text(lineStr, style: style));
      return list;
    }

    return Card(
      color: Colors.transparent,
      elevation: 4.0,
      child: Container(
        width: screenSize.width / 1.7,
        // height: screenSize.height / 1.7,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[...buildQuestion()],
        ),
      ),
    );
  }
}
