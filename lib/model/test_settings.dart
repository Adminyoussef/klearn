import 'package:klearn/model/test_enum.dart';

class TestSettings {
  TestType testType;
  int numOfQuestions;
  bool isTimeBoxed;
  int testLength; //in minutes

  TestSettings(
      {required this.testType,
      required this.numOfQuestions,
      this.isTimeBoxed = false,
      this.testLength = 0});
}
