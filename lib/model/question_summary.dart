import 'package:klearn/model/answer.dart';
import 'package:klearn/model/question.dart';

class QuestionSummary {
  Question question;
  Answer answer;
  Duration duration;
  QuestionSummary({required this.question, required this.answer, required this.duration});
}
