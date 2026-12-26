import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/match_request.dart';
import '../../../core/models/sport.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/load_error.dart';
import '../../../shared/widgets/select_tile.dart';
import '../../onboarding/data/user_sports_repository.dart';
import '../data/match_request_repository.dart';

/// Step 1 of a match request. A sport that already has a waiting request
/// opens that request instead of starting a new one.
class SelectSportScreen extends ConsumerWidget {
  const SelectSportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(waitingRequestsProvider);
    // Only affects the order, so the screen doesn't wait for it
    final mine = {
      for (final a in ref.watch(mySportsProvider).valueOrNull ?? <SportAnswer>[])
        a.sport,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('เลือกกีฬา')),
      body: waiting.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => LoadError(
          onRetry: () => ref.invalidate(waitingRequestsProvider),
        ),
        data: (requests) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('วันนี้อยากเล่นอะไร?',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            for (final s in [
              ...Sport.values.where(mine.contains),
              ...Sport.values.where((s) => !mine.contains(s)),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SportCard(
                  sport: s,
                  isMine: mine.contains(s),
                  request: requests.where((r) => r.sport == s).firstOrNull,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SportCard extends StatelessWidget {
  const _SportCard({required this.sport, required this.isMine, this.request});

  final Sport sport;
  final bool isMine;
  final MatchRequest? request;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final note = r != null
        ? 'กำลังรอจับคู่ ${formatDate(r.start)} ${formatTime(r.start)}'
        : isMine
            ? 'กีฬาของคุณ'
            : null;
    return SelectTile(
      selected: r != null,
      onTap: () => r != null
          ? context.go(Routes.matchRequest, extra: r)
          : context.go(Routes.selectCourt(sport)),
      child: Row(
        children: [
          Icon(sport.icon, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sport.labelTh,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
                if (note != null)
                  Text(note,
                      style: TextStyle(
                          color: r != null
                              ? AppColors.black
                              : AppColors.greyText)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
