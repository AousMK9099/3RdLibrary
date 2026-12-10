import 'package:flutter/material.dart';

class PageTitle extends StatelessWidget {
  final String text;
  final List<Widget> actions;
  const PageTitle(this.text, {super.key, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          ...actions,
        ],
      ),
    );
  }
}
Color cardFill(BuildContext context) {
  final s = Theme.of(context).colorScheme;
  return Color.alphaBlend(s.primary.withOpacity(0.10), s.surface);
}
