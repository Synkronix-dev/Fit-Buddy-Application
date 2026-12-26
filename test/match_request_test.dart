import 'package:fit_buddy/app.dart';
import 'package:fit_buddy/core/models/match_request.dart';
import 'package:fit_buddy/core/models/sport.dart';
import 'package:fit_buddy/features/matching/data/match_request_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Runs the real app and router without Supabase keys (dev mode).
void main() {
  final now = DateTime(2026, 12, 26, 12);

  test('validateSlot', () {
    DateTime at(int h) => DateTime(2026, 12, 26, h);
    expect(validateSlot(at(13), at(15), now), isNull);
    expect(validateSlot(at(12), at(15), now), isNotNull); // already started
    expect(validateSlot(at(15), at(15), now), isNotNull); // no length
    expect(validateSlot(at(15), at(14), now), isNotNull);
  });

  test('match request converts to and from table rows', () {
    final r = MatchRequest(
      sport: Sport.football,
      start: DateTime(2027, 1, 5, 9, 5),
      end: DateTime(2027, 1, 5, 11),
      positions: {'ST'},
    );
    final row = r.toInsert('u1');
    expect(row, {
      'user_id': 'u1',
      'sport': 'football',
      'court_id': null,
      'play_date': '2027-01-05',
      'start_time': '09:05',
      'end_time': '11:00',
      'positions': ['ST'],
    });
    // Postgres returns times with seconds
    final back = MatchRequest.fromJson({
      ...row,
      'id': 7,
      'start_time': '09:05:00',
      'end_time': '11:00:00',
      'courts': null,
    });
    expect(back.start, r.start);
    expect(back.end, r.end);
    expect(back.court, isNull);
    expect(back.positions, {'ST'});
  });

  testWidgets('request a match, see it waiting, cancel it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: FitBuddyApp()));
    await tester.pumpAndSettle();
    final container =
        ProviderScope.containerOf(tester.element(find.byType(FitBuddyApp)));
    final repo = container.read(matchRequestRepositoryProvider);

    await tester.tap(find.text('sports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ฟุตบอล'));
    await tester.pumpAndSettle();

    // Next is disabled until a court is chosen; choose by its map pin
    final next = find.widgetWithText(ElevatedButton, 'ถัดไป');
    expect(tester.widget<ElevatedButton>(next).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('court-pin-2')));
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.text('TU Football Field'), findsOneWidget);
    await tester.tap(find.text('ST'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Match'));
    await tester.pumpAndSettle();

    expect(find.text('กำลังรอจับคู่'), findsOneWidget);
    final saved = (await repo.fetchWaiting()).single;
    expect(saved.court!.id, 2);
    expect(saved.positions, {'ST'});

    // The sport now opens the waiting request, which can be cancelled
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('กำลังรอจับคู่'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ยกเลิกคำขอ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ยกเลิกคำขอ').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('กำลังรอจับคู่'), findsNothing);
    expect(await repo.fetchWaiting(), isEmpty);
  });

  testWidgets('map tab pin starts a request at that court', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FitBuddyApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('court-pin-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('หาเพื่อนเล่นที่นี่'));
    await tester.pumpAndSettle();
    expect(find.text('TU Basketball Court'), findsOneWidget);
    expect(find.text('Match'), findsOneWidget);
  });
}
