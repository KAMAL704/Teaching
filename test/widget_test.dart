import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coaching/app.dart';

void main() {
  testWidgets(
    'shows Backend Configuration Required screen when Supabase env is missing',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: SmartCoachingApp(supabaseReady: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Backend Configuration Required'), findsOneWidget);
      expect(
        find.text('flutter run --dart-define-from-file=.env'),
        findsOneWidget,
      );
      expect(find.byType(MaterialApp), findsOneWidget);
    },
  );
}
