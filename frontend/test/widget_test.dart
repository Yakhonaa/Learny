import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learny/main.dart';

void main() {
  testWidgets('LearnyApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(const LearnyApp());
    await tester.pump();

    expect(find.byType(Scaffold), findsOneWidget);
  });
}
