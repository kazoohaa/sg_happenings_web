import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/router/routes.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          const _Logo(),
          const Spacer(),
          TextButton.icon(
            onPressed: () => context.go(Routes.login),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF111827),
            ),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text(
              'Logout',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo: red location pin with plus + "SG Happenings" text (reference style).
class _Logo extends StatelessWidget {
  const _Logo();

  static const Color _brandRed = Color(0xFFE85D52);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.add_location, color: _brandRed, size: 38),
        const SizedBox(width: 10),
        Text(
          'SG Happenings',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: _brandRed,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

