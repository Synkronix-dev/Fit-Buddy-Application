import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/fit_buddy_logo.dart';

class _MenuItem {
  const _MenuItem(this.label, this.icon, [this.route]);
  final String label;
  final IconData icon;
  final String? route; // null = scheduled for a later week
}

const _menu = [
  _MenuItem('calendar', Icons.calendar_month_outlined),
  _MenuItem('shop', Icons.shopping_bag_outlined),
  _MenuItem('events', Icons.festival_outlined),
  _MenuItem('sports', Icons.sports_basketball_outlined, Routes.sports),
  _MenuItem('trade', Icons.handshake_outlined, Routes.trade),
  _MenuItem('service', Icons.headset_mic_outlined),
  _MenuItem('redeem', Icons.card_giftcard_outlined, Routes.redeem),
  _MenuItem('score board', Icons.scoreboard_outlined),
  _MenuItem('calsolution', Icons.monitor_heart_outlined),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            Row(
              children: [
                const FitBuddyLogo(),
                const Spacer(),
                Badge(
                  label: const Text('4'),
                  backgroundColor: AppColors.badge,
                  child: IconButton(
                    icon: const Icon(Icons.notifications_none, size: 30),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'ค้นหา',
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.lime, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Banner carousel (real images come later)
            AspectRatio(
              aspectRatio: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3FAE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(Icons.sports_tennis,
                      size: 64, color: Colors.white70),
                ),
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              children: [
                for (final item in _menu)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (item.route != null) {
                        context.go(item.route!);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('${item.label} – เร็วๆ นี้')),
                        );
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item.icon, size: 48),
                        const SizedBox(height: 6),
                        Text(item.label,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
