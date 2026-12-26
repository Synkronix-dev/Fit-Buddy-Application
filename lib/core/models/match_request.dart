import 'court.dart';
import 'sport.dart';

/// A row of the `match_requests` table.
class MatchRequest {
  const MatchRequest({
    this.id,
    required this.sport,
    required this.start,
    required this.end,
    this.court,
    this.positions = const {},
  });

  /// Expects the court embedded: `select('*, courts(*)')`.
  factory MatchRequest.fromJson(Map<String, dynamic> json) {
    final date = json['play_date'] as String;
    final court = json['courts'] as Map<String, dynamic>?;
    return MatchRequest(
      id: json['id'] as int,
      sport: Sport.values.byName(json['sport'] as String),
      start: DateTime.parse('$date ${json['start_time']}'),
      end: DateTime.parse('$date ${json['end_time']}'),
      court: court == null ? null : Court.fromJson(court),
      positions: {...(json['positions'] as List).cast<String>()},
    );
  }

  final int? id; // null until saved
  final Sport sport;

  /// Local time; both are on the same day.
  final DateTime start;
  final DateTime end;

  /// null = any court
  final Court? court;
  final Set<String> positions;

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'sport': sport.name,
        'court_id': court?.id,
        'play_date': '${start.year.toString().padLeft(4, '0')}-'
            '${_two(start.month)}-${_two(start.day)}',
        'start_time': formatTime(start),
        'end_time': formatTime(end),
        'positions': positions.toList(),
      };
}

String _two(int n) => n.toString().padLeft(2, '0');

/// 24-hour time, e.g. 18:05
String formatTime(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

const _weekdays = ['จ.', 'อ.', 'พ.', 'พฤ.', 'ศ.', 'ส.', 'อา.'];

/// Short Thai weekday and date, e.g. ส. 26/12/2026
String formatDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day}/${d.month}/${d.year}';

/// Returns a Thai error message, or null when the slot can be requested.
String? validateSlot(DateTime start, DateTime end, DateTime now) {
  if (!start.isAfter(now)) return 'เวลาเริ่มผ่านไปแล้ว';
  if (!end.isAfter(start)) return 'เวลาจบต้องอยู่หลังเวลาเริ่ม';
  return null;
}
