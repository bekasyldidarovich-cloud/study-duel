import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studyduel/shared/widgets/app_button.dart';

void main() {
  testWidgets('AppButton renders and handles taps', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'Start duel',
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    expect(find.text('Start duel'), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(taps, 1);
  });
}
