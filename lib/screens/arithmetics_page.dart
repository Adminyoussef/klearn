import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/arithmetic_form_model.dart';
import 'package:klearn/model/arithmetic_test_settings.dart';
import 'package:klearn/utils/localization.dart';
import 'package:klearn/widgets/arithmetics_questions.dart';
import 'package:klearn/widgets/side_drawer.dart';

class ArithmeticsPage extends HookConsumerWidget {
  final ArithmeticTestSettings? settings;
  ArithmeticsPage({this.settings});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.tr(AppStrings.arithmeticQuestions)),
      ),
      body: Container(
          child: ArithmeticsQuestions(
              settings: settings != null
                  ? settings
                  : ArithmeticFormModel().toSettings())),
      drawer: SideDrawer(),
    );
  }
}
