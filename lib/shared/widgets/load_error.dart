import 'package:flutter/material.dart';

/// Shown when data couldn't be loaded, with a retry button.
class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('โหลดข้อมูลไม่สำเร็จ'),
            TextButton(onPressed: onRetry, child: const Text('ลองใหม่')),
          ],
        ),
      );
}
