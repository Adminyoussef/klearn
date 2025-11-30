import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/utils/localization.dart';
import 'package:klearn/widgets/arithmetics_setup_form.dart';
import 'package:klearn/widgets/side_drawer.dart';

class ArithmeticsFormPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.tr(AppStrings.arithmetics)),
      ),
      body: Container(child: ArithmeticsForm()),
      drawer: SideDrawer(),
    );
  }
}
