import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/app_state.dart';
import 'package:klearn/model/arithmetic_answer.dart';
import 'package:klearn/model/arithmetic_question.dart';
import 'package:klearn/model/question_summary.dart';
import 'package:klearn/screens/arithmetics_form_page.dart';
import 'package:klearn/utils/localization.dart';
import 'package:klearn/utils/responsive.dart';
import 'package:klearn/widgets/side_drawer.dart';

class ArithmeticSummaryListItem extends StatelessWidget {
  QuestionSummary summary;
  ArithmeticSummaryListItem({required this.summary});

  @override
  Widget build(BuildContext context) {
    final fontSize = Responsive.getValue(context, 18.0, 24.0, 32.0);
    final style = TextStyle(
        color: Colors.blueAccent, fontSize: fontSize, fontFamily: 'RobotoMono');
    return Semantics(
      container: true,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        // color: summary.question.validateAnswer(summary.answer)
        //     ? Colors.green
        //     : Colors.red,
        child: SafeArea(
          top: false,
          bottom: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                summary.question.toString(),
                style: style,
              ),
              Text(
                summary.answer.toString() +
                    ' (${summary.question.answer.toString()})',
                style: style,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ArithmeticsSummaryPage extends HookConsumerWidget {
  final List<QuestionSummary> summary;
  ArithmeticsSummaryPage({required this.summary});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.tr(AppStrings.arithmeticsSummary)),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ArithmeticsFormPage()));
            },
          )
        ],
      ),
      body: GridView.extent(
        maxCrossAxisExtent: Responsive.getValue(context, 140.0, 220.0, 280.0),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.65,
        padding: const EdgeInsets.all(12.0),
        children: List.generate(
          summary.length,
          (index) {
            final _summary = summary[index];
            return ArithmeticSummaryGridItem(
              summary: _summary,
              language: language,
            );
          },
        ),
      ),
      drawer: SideDrawer(),
    );
  }
}

class ArithmeticSummaryGridItem extends StatefulWidget {
  QuestionSummary summary;
  bool showAnswer;
  final AppLanguage language;
  ArithmeticSummaryGridItem(
      {required this.summary, required this.language, this.showAnswer = false});

  @override
  _ArithmeticSummaryGridItemState createState() =>
      _ArithmeticSummaryGridItemState(showAnswer: this.showAnswer);
}

class _ArithmeticSummaryGridItemState extends State<ArithmeticSummaryGridItem> {
  bool showAnswer;
  _ArithmeticSummaryGridItemState({this.showAnswer = false});
  @override
  Widget build(BuildContext context) {
    final fontSize = Responsive.getValue(context, 18.0, 24.0, 26.0);
    final style = TextStyle(
        color: Colors.blueAccent, fontSize: fontSize, fontFamily: 'RobotoMono');
    ArithmeticQuestion question = widget.summary.question as ArithmeticQuestion;
    ArithmeticAnswer answer = widget.summary.answer as ArithmeticAnswer;
    int maxLength = question.numbers.reduce((n1, n2) =>
        n1.toString().length > n2.toString().length
            ? n1.toString().length
            : n2.toString().length);
    maxLength = maxLength > answer.answer.toString().length
        ? maxLength
        : answer.answer.toString().length;
    return InkWell(
      onTap: () => {
        setState(() {
          showAnswer = !showAnswer;
        })
      },
      child: Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
          child: SafeArea(
            top: false,
            bottom: false,
            child: FittedBox(
              alignment: Alignment.topCenter,
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  ...List.generate(question.numbers.length, (index) {
                    final number = question.numbers[index];
                    final textDirection = widget.language == AppLanguage.arabic
                        ? TextDirection.rtl
                        : TextDirection.ltr;
                    if (index != question.numbers.length - 1) {
                      final text = localizeDigitsFor(
                          widget.language, number.toString().padLeft(maxLength + 2));
                      return Text(
                        text,
                        style: style,
                        textDirection: textDirection,
                      );
                    } else {
                      final text = localizeDigitsFor(
                          widget.language,
                          '${ArithmeticQuestion.getOperationString(question.operation)} $number'
                              .toString()
                              .padLeft(maxLength - 2));
                      return Text(
                        text,
                        style: style,
                        textDirection: textDirection,
                      );
                    }
                  }),
                  Text(
                    ''.padLeft(maxLength + 6, '-'),
                    style: style,
                  ),
                  Text(
                    localizeDigitsFor(
                        widget.language,
                        (showAnswer
                                ? question.answer.toString().padLeft(maxLength + 2)
                                : answer.toString().padLeft(maxLength + 2))
                            .toString()),
                    style: style.copyWith(
                        color: widget.summary.question
                                .validateAnswer(widget.summary.answer)
                            ? Colors.green
                            : Colors.red),
                    textDirection: widget.language == AppLanguage.arabic
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                  Text(
                    ''.padLeft(maxLength + 6, '-'),
                    style: style,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
