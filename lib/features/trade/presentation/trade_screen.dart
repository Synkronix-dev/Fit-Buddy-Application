import 'package:flutter/material.dart';

import '../../../shared/widgets/coming_soon.dart';

class TradeScreen extends StatelessWidget {
  const TradeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const ComingSoon(title: 'Trade', week: 'หลัง MVP');
}
