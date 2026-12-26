import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/court.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/court_map.dart';
import '../../../shared/widgets/load_error.dart';
import '../../matching/data/courts_repository.dart';

/// Every court on one map; a pin leads into a match request there.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: ref.watch(courtsProvider(null)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => LoadError(
              onRetry: () => ref.invalidate(courtsProvider(null)),
            ),
            data: (courts) => CourtMap(
              courts: courts,
              onSelect: (c) => _showCourt(context, c),
            ),
          ),
    );
  }

  void _showCourt(BuildContext context, Court court) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(court.sport.icon, size: 36),
                title: Text(court.name),
                subtitle: court.address == null ? null : Text(court.address!),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  context.go(Routes.matchDetails(court.sport), extra: court);
                },
                child: const Text('หาเพื่อนเล่นที่นี่'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
