import 'package:flutter/material.dart';

import '../../../shared/widgets/coming_soon.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(title: 'Messages', week: 'สัปดาห์ 5');
}
