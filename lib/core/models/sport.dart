import 'package:flutter/material.dart';

/// Mirrors the `sport` enum in supabase/migrations/0001_init.sql.
enum Sport {
  badminton('Badminton', 'แบดมินตัน', Icons.sports_tennis,
      ['Singles', 'Doubles']),
  football('Football', 'ฟุตบอล', Icons.sports_soccer,
      ['GK', 'CB', 'FB', 'CM', 'WG', 'ST']),
  basketball('Basketball', 'บาสเกตบอล', Icons.sports_basketball,
      ['PG', 'SG', 'SF', 'PF', 'C']);

  const Sport(this.label, this.labelTh, this.icon, this.positions);

  final String label;
  final String labelTh;
  final IconData icon;

  /// Choices on the onboarding "position" question. For badminton these are
  /// play formats rather than positions.
  final List<String> positions;
}

/// Labels for `user_sports.level` (1–5).
const skillLevels = {
  1: 'มือใหม่',
  2: 'พื้นฐาน',
  3: 'ปานกลาง',
  4: 'เก่ง',
  5: 'ระดับแข่งขัน',
};
