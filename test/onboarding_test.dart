import 'package:fit_buddy/features/auth/presentation/sign_up_screen.dart';
import 'package:fit_buddy/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// Tests run without Supabase keys, so repositories are no-ops (dev mode).
Widget _app(Widget home) => ProviderScope(
      child: MaterialApp.router(
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, __) => home),
          GoRoute(path: '/home', builder: (_, __) => const Text('HOME')),
          GoRoute(path: '/onboarding', builder: (_, __) => const Text('OB')),
        ]),
      ),
    );

void main() {
  test('email and password validators', () {
    expect(validateEmail('a@b.co'), isNull);
    expect(validateEmail('not-an-email'), isNotNull);
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });

  testWidgets('sign up checks matching passwords', (tester) async {
    await tester.pumpWidget(_app(const SignUpScreen()));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ploy');
    await tester.enterText(fields.at(1), 'ploy@example.com');
    await tester.enterText(fields.at(2), 'secret1');
    await tester.enterText(fields.at(3), 'secret2');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pump();
    expect(find.text('รหัสผ่านไม่ตรงกัน'), findsOneWidget);

    await tester.enterText(fields.at(3), 'secret1');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('OB'), findsOneWidget);
  });

  testWidgets('onboarding: pick sport, level, position, finish',
      (tester) async {
    await tester.pumpWidget(_app(const OnboardingScreen()));

    // Next is disabled until a sport is chosen
    final next = find.widgetWithText(ElevatedButton, 'ถัดไป');
    expect(tester.widget<ElevatedButton>(next).onPressed, isNull);

    await tester.tap(find.text('ฟุตบอล'));
    await tester.pump();
    await tester.tap(next);
    await tester.pump();

    expect(find.text('ระดับฝีมือ'), findsOneWidget);
    await tester.tap(find.text('3. ปานกลาง'));
    await tester.scrollUntilVisible(find.text('ST'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('ST'));
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, 'เสร็จสิ้น'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });
}
