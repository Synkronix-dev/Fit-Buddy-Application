import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/court.dart';
import '../../../core/models/sport.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/court_map.dart';
import '../../../shared/widgets/load_error.dart';
import '../../../shared/widgets/select_tile.dart';
import '../data/courts_repository.dart';

/// Step 2: pick a court on the map or in the list, or "any court".
class SelectCourtScreen extends ConsumerStatefulWidget {
  const SelectCourtScreen({super.key, required this.sport, this.initialCourt});

  final Sport sport;
  final Court? initialCourt;

  @override
  ConsumerState<SelectCourtScreen> createState() => _SelectCourtScreenState();
}

class _SelectCourtScreenState extends ConsumerState<SelectCourtScreen> {
  late Court? _court = widget.initialCourt;
  bool _any = false;

  void _select(Court? court) => setState(() {
        _court = court;
        _any = court == null;
      });

  @override
  Widget build(BuildContext context) {
    final courts = ref.watch(courtsProvider(widget.sport));
    return Scaffold(
      appBar: AppBar(title: Text('เลือกสนาม${widget.sport.labelTh}')),
      body: courts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => LoadError(
          onRetry: () => ref.invalidate(courtsProvider(widget.sport)),
        ),
        data: (courts) => Column(
          children: [
            Expanded(
              child: CourtMap(
                  courts: courts, selected: _court, onSelect: _select),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _tile(null, 'สนามไหนก็ได้', 'มีโอกาสจับคู่ได้มากขึ้น'),
                  for (final c in courts) _tile(c, c.name, c.address),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton(
                onPressed: _any || _court != null
                    ? () => context.go(Routes.matchDetails(widget.sport),
                        extra: _court)
                    : null,
                child: const Text('ถัดไป'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Court? court, String title, String? subtitle) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SelectTile(
          selected: court == null ? _any : _court?.id == court.id,
          onTap: () => _select(court),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (subtitle != null) Text(subtitle),
            ],
          ),
        ),
      );
}
