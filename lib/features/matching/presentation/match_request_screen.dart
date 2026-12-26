import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/match_request.dart';
import '../../../core/router/app_router.dart';
import '../data/match_request_repository.dart';

/// Summary of a saved request, with cancel.
/// Week 4 turns this into the realtime waiting screen.
class MatchRequestScreen extends ConsumerStatefulWidget {
  const MatchRequestScreen({super.key, required this.request});

  final MatchRequest request;

  @override
  ConsumerState<MatchRequestScreen> createState() => _MatchRequestScreenState();
}

class _MatchRequestScreenState extends ConsumerState<MatchRequestScreen> {
  bool _cancelling = false;

  Future<void> _cancel() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยกเลิกคำขอนี้?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ไม่'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ยกเลิกคำขอ'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      await ref
          .read(matchRequestRepositoryProvider)
          .cancel(widget.request.id!);
      ref.invalidate(waitingRequestsProvider);
      if (mounted) context.go(Routes.sports);
    } catch (e) {
      debugPrint('Cancelling match request failed: $e');
      if (!mounted) return;
      setState(() => _cancelling = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ยกเลิกไม่สำเร็จ กรุณาลองใหม่')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return Scaffold(
      appBar: AppBar(title: const Text('คำขอจับคู่')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.hourglass_top, size: 64),
          const SizedBox(height: 12),
          Text('กำลังรอจับคู่',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          ListTile(leading: Icon(r.sport.icon), title: Text(r.sport.labelTh)),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(r.court?.name ?? 'สนามไหนก็ได้'),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(formatDate(r.start)),
            subtitle: Text('${formatTime(r.start)} – ${formatTime(r.end)}'),
          ),
          if (r.positions.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(r.positions.join(', ')),
            ),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton(
              onPressed: () => context.go(Routes.home),
              child: const Text('กลับหน้าหลัก'),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _cancelling ? null : _cancel,
              child: const Text('ยกเลิกคำขอ'),
            ),
          ),
        ],
      ),
    );
  }
}
