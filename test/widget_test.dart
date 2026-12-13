import 'package:fit_buddy/shared/widgets/fit_buddy_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('logo shows Fit and Buddy', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: FitBuddyLogo())),
    );
    expect(find.textContaining('Fit', findRichText: true), findsOneWidget);
    expect(find.textContaining('Buddy', findRichText: true), findsOneWidget);
  });
}
