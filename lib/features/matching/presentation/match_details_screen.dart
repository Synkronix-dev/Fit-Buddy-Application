import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/court.dart';
import '../../../core/models/match_request.dart';
import '../../../core/models/sport.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../onboarding/data/user_sports_repository.dart';
import '../data/match_request_repository.dart';

/// Step 3: date, time and positions, then "Match" saves the request.
class MatchDetailsScreen extends ConsumerStatefulWidget {
  const MatchDetailsScreen({super.key, required this.sport, this.court});

  final Sport sport;

  /// null = any court
  final Court? court;

  @override
  ConsumerState<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends ConsumerState<MatchDetailsScreen> {
  static const _daysAhead = 14;

  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;

  /// null until the user changes the ones saved at onboarding
  Set<String>? _positions;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Next full hour for 2 hours, or tomorrow evening when it's late
    final now = DateTime.now();
    final late = now.hour >= 21;
    _date = DateTime(now.year, now.month, now.day + (late ? 1 : 0));
    final hour = late ? 18 : now.hour + 1;
    _start = TimeOfDay(hour: hour, minute: 0);
    _end = hour + 2 < 24
        ? TimeOfDay(hour: hour + 2, minute: 0)
        : const TimeOfDay(hour: 23, minute: 59);
  }

  DateTime _at(TimeOfDay t) =>
      DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);

  Set<String> _savedPositions(List<SportAnswer>? answers) => {
        for (final a in answers ?? <SportAnswer>[])
          if (a.sport == widget.sport) ...a.positions,
      };

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day + _daysAhead),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _submit() async {
    final start = _at(_start);
    final end = _at(_end);
    final error = validateSlot(start, end, DateTime.now());
    if (error != null) return _toast(error);

    setState(() => _saving = true);
    try {
      final positions =
          _positions ?? _savedPositions(await ref.read(mySportsProvider.future));
      final saved = await ref.read(matchRequestRepositoryProvider).create(
            MatchRequest(
              sport: widget.sport,
              start: start,
              end: end,
              court: widget.court,
              positions: positions,
            ),
          );
      ref.invalidate(waitingRequestsProvider);
      if (mounted) context.go(Routes.matchRequest, extra: saved);
    } on DuplicateRequestException {
      ref.invalidate(waitingRequestsProvider);
      _toast('คุณมีคำขอ${widget.sport.labelTh}ที่กำลังรอจับคู่อยู่แล้ว');
    } catch (e) {
      debugPrint('Saving match request failed: $e');
      _toast('บันทึกไม่สำเร็จ กรุณาลองใหม่');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleLarge;
    // Watched even after an edit so the provider stays loaded for _submit
    final saved = _savedPositions(ref.watch(mySportsProvider).valueOrNull);
    final positions = _positions ?? saved;

    return Scaffold(
      appBar: AppBar(title: const Text('วันและเวลา')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(widget.sport.icon, size: 36),
                  title: Text(widget.sport.labelTh),
                  subtitle: Text(widget.court?.name ?? 'สนามไหนก็ได้'),
                ),
                const Divider(height: 32),
                Text('วันที่เล่น', style: title),
                const SizedBox(height: 8),
                _PickerButton(
                  icon: Icons.calendar_month_outlined,
                  label: formatDate(_date),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 24),
                Text('เวลา', style: title),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _PickerButton(
                        icon: Icons.schedule,
                        label: 'เริ่ม ${formatTime(_at(_start))}',
                        onTap: () => _pickTime(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PickerButton(
                        icon: Icons.schedule,
                        label: 'จบ ${formatTime(_at(_end))}',
                        onTap: () => _pickTime(isStart: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                    widget.sport == Sport.badminton
                        ? 'รูปแบบที่เล่น'
                        : 'ตำแหน่ง',
                    style: title),
                const Text('ไม่เลือกก็ได้',
                    style: TextStyle(color: AppColors.greyText)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in widget.sport.positions)
                      FilterChip(
                        label: Text(p),
                        selected: positions.contains(p),
                        selectedColor: AppColors.lime,
                        onSelected: (on) => setState(() => _positions = {
                              ...positions.where((x) => x != p),
                              if (on) p,
                            }),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Match'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: Icon(icon),
        label: Text(label),
        onPressed: onTap,
      );
}
