import 'package:devpath_mobile/core/theme/app_colors.dart';
import 'package:devpath_mobile/core/widgets/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('StatusPill formats all 4 backend enums in sentence case', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              StatusPill(status: 'SUBMITTED'),
              StatusPill(status: 'UNDER_REVIEW'),
              StatusPill(status: 'ACCEPTED'),
              StatusPill(status: 'REJECTED'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('Under review'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);

    // Ensure raw uppercase enums are never shown
    expect(find.text('UNDER_REVIEW'), findsNothing);
    expect(find.text('ACCEPTED'), findsNothing);
    expect(find.text('REJECTED'), findsNothing);

    // Verify accepted pill uses the soft green tint color
    final acceptedText = tester.widget<Text>(find.text('Accepted'));
    expect(acceptedText.style?.color, AppColors.matchText);
  });
}
