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

class UserSportsRepository {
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
