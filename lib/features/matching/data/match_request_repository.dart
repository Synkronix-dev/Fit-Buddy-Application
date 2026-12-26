import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/models/match_request.dart';

final matchRequestRepositoryProvider =
    Provider<MatchRequestRepository>((_) => MatchRequestRepository());

/// The signed-in user's requests that are still waiting for a match.
final waitingRequestsProvider = FutureProvider.autoDispose<List<MatchRequest>>(
  (ref) => ref.watch(matchRequestRepositoryProvider).fetchWaiting(),
);

/// The user already has a waiting request for this sport.
class DuplicateRequestException implements Exception {}

class MatchRequestRepository {
  // Stands in for the table when running without Supabase keys.
  final _devRequests = <MatchRequest>[];
  int _devNextId = 1;

  Future<MatchRequest> create(MatchRequest request) async {
    if (!Env.isConfigured) {
      if (_devRequests.any((r) => r.sport == request.sport)) {
        throw DuplicateRequestException();
      }
      final saved = MatchRequest(
        id: _devNextId++,
        sport: request.sport,
        start: request.start,
        end: request.end,
        court: request.court,
        positions: request.positions,
      );
      _devRequests.add(saved);
      return saved;
    }

    final db = Supabase.instance.client;
    try {
      final row = await db
          .from('match_requests')
          .insert(request.toInsert(db.auth.currentUser!.id))
          .select('*, courts(*)')
          .single();
      return MatchRequest.fromJson(row);
    } on PostgrestException catch (e) {
      // unique_violation on match_requests_one_waiting
      if (e.code == '23505') throw DuplicateRequestException();
      rethrow;
    }
  }

  Future<List<MatchRequest>> fetchWaiting() async {
    if (!Env.isConfigured) return List.of(_devRequests);
    final db = Supabase.instance.client;
    final rows = await db
        .from('match_requests')
        .select('*, courts(*)')
        .eq('user_id', db.auth.currentUser!.id)
        .eq('status', 'waiting')
        .order('play_date');
    // Past requests stay 'waiting' until the next insert expires them
    final now = DateTime.now();
    return rows
        .map(MatchRequest.fromJson)
        .where((r) => r.start.isAfter(now))
        .toList();
  }

  Future<void> cancel(int id) async {
    if (!Env.isConfigured) {
      _devRequests.removeWhere((r) => r.id == id);
      return;
    }
    await Supabase.instance.client
        .from('match_requests')
        .update({'status': 'cancelled'})
        .eq('id', id)
        .eq('status', 'waiting');
  }
}
