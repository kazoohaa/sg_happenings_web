import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/router/routes.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      color: const Color(0xFFF8F1E6),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Image.asset(
            'assets/SG_Happenings_Logo_Vertical.png',
            height: 32,
            filterQuality: FilterQuality.medium,
          ),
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

