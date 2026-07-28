import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_parents_system/core/widgets/app_text_field.dart';

void main() {
  Widget wrap(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(402, 844),
      builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
    );
  }

  testWidgets('renders label and hint, and obscures text when requested', (tester) async {
    await tester.pumpWidget(wrap(const AppTextField(
      label: 'Password',
      hint: 'Enter your password',
      obscureText: true,
    )));

    expect(find.text('PASSWORD'), findsOneWidget);
    final editableText = tester.widget<EditableText>(find.descendant(
      of: find.byType(TextFormField),
      matching: find.byType(EditableText),
    ));
    expect(editableText.obscureText, isTrue);
  });

  testWidgets('calls validator when form is validated', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(wrap(Form(
      key: formKey,
      child: AppTextField(
        label: 'Email',
        hint: 'you@example.com',
        validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
      ),
    )));

    expect(formKey.currentState!.validate(), isFalse);
  });
}
