import 'package:flutter/material.dart';

/// Placeholder body for screens scheduled in a later week of the roadmap.
class ComingSoon extends StatelessWidget {
  const ComingSoon(
      {super.key, required this.title, required this.week, this.actions});

  final String title;
  final String week;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Center(
        child: Text(
          '$title\nกำลังพัฒนา ($week)',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
