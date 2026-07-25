import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eduz/main.dart';

void main() {
  testWidgets('Avyra app launches without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: EduzApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
