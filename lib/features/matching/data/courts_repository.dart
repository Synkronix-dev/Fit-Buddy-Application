import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/models/court.dart';
import '../../../core/models/sport.dart';

final courtsRepositoryProvider =
    Provider<CourtsRepository>((_) => CourtsRepository());

/// Courts for one sport, or every court when the sport is null.
final courtsProvider = FutureProvider.autoDispose.family<List<Court>, Sport?>(
  (ref, sport) => ref.watch(courtsRepositoryProvider).fetch(sport),
);

class CourtsRepository {
  Future<List<Court>> fetch(Sport? sport) async {
    if (!Env.isConfigured) {
      return [
        for (final c in _devCourts)
          if (sport == null || c.sport == sport) c,
      ];
    }
    var query = Supabase.instance.client.from('courts').select();
    if (sport != null) query = query.eq('sport', sport.name);
    final rows = await query.order('name');
    return rows.map(Court.fromJson).toList();
  }
}

/// Same samples as 0001_init.sql, for running without Supabase keys.
const _devCourts = [
  Court(
      id: 1,
      name: 'TU Sport Center – Badminton',
      sport: Sport.badminton,
      address: 'Thammasat Rangsit',
      lat: 14.0705,
      lng: 100.6030),
  Court(
      id: 2,
      name: 'TU Football Field',
      sport: Sport.football,
      address: 'Thammasat Rangsit',
      lat: 14.0690,
      lng: 100.6005),
  Court(
      id: 3,
      name: 'TU Basketball Court',
      sport: Sport.basketball,
      address: 'Thammasat Rangsit',
      lat: 14.0712,
      lng: 100.6018),
];
