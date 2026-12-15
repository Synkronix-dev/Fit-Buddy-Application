import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/sport.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_repository.dart';
import '../data/user_sports_repository.dart';

/// First-time questions: which sports, then level and positions per sport.
/// Page 0 picks sports; pages 1..n each cover one chosen sport.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _answers = <Sport, SportAnswer>{};
  int _page = 0;
  bool _saving = false;

  List<SportAnswer> get _chosen =>
      [for (final s in Sport.values) if (_answers[s] != null) _answers[s]!];

  bool get _isLast => _page > 0 && _page == _chosen.length;

  Future<void> _next() async {
    if (!_isLast) {
      setState(() => _page++);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(userSportsRepositoryProvider).save(_chosen);
      await ref.read(authRepositoryProvider).markOnboarded();
      if (mounted) context.go(Routes.home);
    } on PostgrestException catch (e) {
      _toast(e.message);
    } on AuthException catch (e) {
      _toast(e.message);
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
    final canContinue = _page > 0 || _chosen.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('เริ่มต้นใช้งาน'),
        automaticallyImplyLeading: false,
        leading: _page > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _page--),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_page + 1) / (_chosen.length + 1),
              color: AppColors.black,
              backgroundColor: AppColors.limeLight,
            ),
            Expanded(
              child: _page == 0
                  ? _SportPicker(
                      selected: _answers.keys.toSet(),
                      onToggle: (s) => setState(() {
                        if (_answers.remove(s) == null) {
                          _answers[s] = SportAnswer(s);
                        }
                      }),
                    )
                  : _SportDetails(
                      answer: _chosen[_page - 1],
                      onChanged: () => setState(() {}),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: canContinue && !_saving ? _next : null,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isLast ? 'เสร็จสิ้น' : 'ถัดไป'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SportPicker extends StatelessWidget {
  const _SportPicker({required this.selected, required this.onToggle});

  final Set<Sport> selected;
  final ValueChanged<Sport> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('คุณเล่นกีฬาอะไรบ้าง?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        const Text('เลือกได้มากกว่า 1 อย่าง',
            style: TextStyle(color: AppColors.greyText)),
        const SizedBox(height: 24),
        for (final s in Sport.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SelectTile(
              selected: selected.contains(s),
              onTap: () => onToggle(s),
              child: Row(
                children: [
                  Icon(s.icon, size: 36),
                  const SizedBox(width: 16),
                  Text(s.labelTh,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  if (selected.contains(s)) const Icon(Icons.check_circle),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SportDetails extends StatelessWidget {
  const _SportDetails({required this.answer, required this.onChanged});

  final SportAnswer answer;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final sport = answer.sport;
    final title = Theme.of(context).textTheme.titleLarge;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            Icon(sport.icon, size: 32),
            const SizedBox(width: 12),
            Text(sport.labelTh,
                style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        const SizedBox(height: 24),
        Text('ระดับฝีมือ', style: title),
        const SizedBox(height: 12),
        for (final e in skillLevels.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SelectTile(
              selected: answer.level == e.key,
              onTap: () {
                answer.level = e.key;
                onChanged();
              },
              child: Text('${e.key}. ${e.value}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        const SizedBox(height: 20),
        Text(sport == Sport.badminton ? 'รูปแบบที่เล่น' : 'ตำแหน่ง',
            style: title),
        const SizedBox(height: 4),
        const Text('ไม่เลือกก็ได้', style: TextStyle(color: AppColors.greyText)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in sport.positions)
              FilterChip(
                label: Text(p),
                selected: answer.positions.contains(p),
                selectedColor: AppColors.lime,
                onSelected: (on) {
                  on ? answer.positions.add(p) : answer.positions.remove(p);
                  onChanged();
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _SelectTile extends StatelessWidget {
  const _SelectTile(
      {required this.selected, required this.onTap, required this.child});

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.lime : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.black),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: child,
        ),
      ),
    );
  }
}
