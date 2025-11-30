import 'package:klearn/model/answer.dart';

class ArithmeticAnswer extends Answer {
  int answer;
  ArithmeticAnswer({required this.answer});
  String toString() {
    return answer.toString();
  }
}
