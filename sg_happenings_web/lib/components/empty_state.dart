import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title = 'Nothing to see here',
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  static const IconData _icon = Icons.inbox_outlined;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: const Color(0xFF374151),
        ) ??
        const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF374151));

    final subtitleStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF6B7280),
        ) ??
        const TextStyle(fontSize: 14, color: Color(0xFF6B7280));

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: const Icon(_icon, size: 44, color: Color(0xFF9CA3AF)),
            ),
            const SizedBox(height: 16),
            Text(title, style: titleStyle, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: subtitleStyle, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

