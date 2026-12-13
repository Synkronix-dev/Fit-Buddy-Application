import 'package:flutter/material.dart';

import '../../../shared/widgets/coming_soon.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(title: 'Profile', week: 'สัปดาห์ 6');
}
