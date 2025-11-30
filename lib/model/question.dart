import 'package:klearn/model/answer.dart';

class Question {
  bool validateAnswer(Answer answer) {
    return false;
  }

  Answer answer;
  Question({required this.answer});
}
