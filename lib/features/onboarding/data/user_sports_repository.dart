import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/models/sport.dart';

final userSportsRepositoryProvider =
    Provider<UserSportsRepository>((_) => UserSportsRepository());

/// One answer from the onboarding questions: a sport, a level and positions.
class SportAnswer {
  SportAnswer(this.sport, {this.level = 1, Set<String>? positions})
      : positions = positions ?? {};

  final Sport sport;
  int level;
  final Set<String> positions;
}

/// The signed-in user's saved sports.
final mySportsProvider = FutureProvider.autoDispose<List<SportAnswer>>(
  (ref) => ref.watch(userSportsRepositoryProvider).fetch(),
);

class UserSportsRepository {
  Future<List<SportAnswer>> fetch() async {
    if (!Env.isConfigured) return [];
    final db = Supabase.instance.client;
    final rows = await db
        .from('user_sports')
        .select()
        .eq('user_id', db.auth.currentUser!.id);
    return [
      for (final r in rows)
        SportAnswer(
          Sport.values.byName(r['sport'] as String),
          level: r['level'] as int? ?? 1,
          positions: {...(r['positions'] as List).cast<String>()},
        ),
    ];
  }

  /// Replaces the signed-in user's rows in `user_sports`.
  Future<void> save(List<SportAnswer> answers) async {
    if (!Env.isConfigured) return;
    final db = Supabase.instance.client;
    final userId = db.auth.currentUser!.id;

    final chosen = answers.map((a) => a.sport.name).toList();
    await db
        .from('user_sports')
        .delete()
        .eq('user_id', userId)
        .not('sport', 'in', '(${chosen.join(',')})');

    await db.from('user_sports').upsert([
      for (final a in answers)
        {
          'user_id': userId,
          'sport': a.sport.name,
          'level': a.level,
          'positions': a.positions.toList(),
        },
    ]);
  }
}
