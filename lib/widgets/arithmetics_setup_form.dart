// Create a Form widget.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:klearn/model/arithmetic_form_model.dart';
import 'package:klearn/screens/arithmetics_page.dart';
import 'package:klearn/utils/localization.dart';

class ArithmeticsForm extends ConsumerStatefulWidget {
  @override
  ArithmeticsFormState createState() {
    return ArithmeticsFormState();
  }
}

class ArithmeticsFormState extends ConsumerState<ArithmeticsForm> {
  final _formKey = GlobalKey<FormState>();
  final _data = ArithmeticFormModel();

  @override
  Widget build(BuildContext context) {
    final translator = ref.tr;
    // Build a Form widget using the _formKey created above.
    return new Container(
      padding: new EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.fromLTRB(0, 50, 0, 20),
              child: Text(translator(AppStrings.operationsTitle)),
            ),
            SwitchListTile(
                title: Text(translator(AppStrings.addition)),
                value: _data.addition,
                onChanged: (bool val) => setState(() => _data.addition = val)),
            SwitchListTile(
                title: Text(translator(AppStrings.subtraction)),
                value: _data.substraction,
                onChanged: (bool val) =>
                    setState(() => _data.substraction = val)),
            SwitchListTile(
                title: Text(translator(AppStrings.multiplication)),
                value: _data.multiplication,
                onChanged: (bool val) =>
                    setState(() => _data.multiplication = val)),
            SwitchListTile(
                title: Text(translator(AppStrings.division)),
                value: _data.division,
                onChanged: (bool val) => setState(() => _data.division = val)),
            TextFormField(
              initialValue: _data.maxDigits.toString(),
              decoration: InputDecoration(
                icon: const Icon(Icons.format_list_numbered),
                hintText: translator(AppStrings.digitsLabel),
                labelText: translator(AppStrings.digitsLabel),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return translator(AppStrings.digitsValidation);
                }
                return null;
              },
              onSaved: (val) =>
                  setState(() => _data.maxDigits = int.tryParse(val ?? '2') ?? 2),
            ),
            SwitchListTile(
                title: Text(translator(AppStrings.byTime)),
                value: _data.timeBoxed,
                onChanged: (bool val) => setState(() => _data.timeBoxed = val)),
            TextFormField(
              initialValue: _data.duration.toString(),
              decoration: InputDecoration(
                icon: const Icon(Icons.timer),
                hintText: translator(AppStrings.durationLabel),
                labelText: translator(AppStrings.durationLabel),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return translator(AppStrings.durationValidation);
                }
                return null;
              },
              onSaved: (val) =>
                  setState(() => _data.duration = int.tryParse(val ?? '5') ?? 5),
            ),
            SwitchListTile(
                title: Text(translator(AppStrings.byQuestions)),
                value: _data.quantityBoxed,
                onChanged: (bool val) =>
                    setState(() => _data.quantityBoxed = val)),
            TextFormField(
              initialValue: _data.quantity.toString(),
              decoration: InputDecoration(
                icon: const Icon(Icons.format_list_numbered),
                hintText: translator(AppStrings.questionsLabel),
                labelText: translator(AppStrings.questionsLabel),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return translator(AppStrings.questionsValidation);
                }
                return null;
              },
              onSaved: (val) =>
                  setState(() => _data.quantity = int.tryParse(val ?? '20') ?? 20),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: ElevatedButton(
                onPressed: () {
                  // Validate returns true if the form is valid, or false
                  // otherwise.
                  if (_formKey.currentState?.validate() ?? false) {
                    _formKey.currentState?.save();
                    // If the form is valid, display a Snackbar.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ArithmeticsPage(
                                settings: _data.toSettings(),
                              )),
                    );
                  }
                },
                child: Text(translator(AppStrings.startTest)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
