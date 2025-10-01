import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _topBar = Color(0xFFF8F1E6);
  static const Color _sidebar = Color(0xFFF6F7F9);
  static const Color _contentBg = Color(0xFFF3F6FB);
  static const Color _iconGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          _Sidebar(),
          VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          Expanded(child: _MainArea()),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: DashboardPage._sidebar,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                selected: true,
              ),
              const SizedBox(height: 8),
              const _SectionHeader('User Management'),
              _NavItem(icon: Icons.category_outlined, label: 'Categories'),
              _Expandable(
                header: const _NavItem(icon: Icons.event_outlined, label: 'Events'),
                children: const [SizedBox(height: 8)],
              ),
              _NavItem(icon: Icons.notifications_none, label: 'Notifications'),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainArea extends StatelessWidget {
  const _MainArea();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 64,
          color: DashboardPage._topBar,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Image.asset(
                'assets/SG_Happenings_Logo_Vertical.png',
                height: 32,
                filterQuality: FilterQuality.medium,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: DashboardPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Dashboard',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 6,
                              height: 18,
                              margin: const EdgeInsets.only(top: 4, right: 10),
                              decoration: BoxDecoration(
                                color: DashboardPage._brandRed,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const Text(
                              'Overview',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, this.selected = false});

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Color bg = selected ? Colors.white : Colors.transparent;
    final List<BoxShadow> shadows = selected
        ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ]
        : const [];
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: shadows,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: DashboardPage._iconGrey, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
            if (label == 'Events' || label == 'User Management')
              const Icon(Icons.expand_more, size: 18, color: Color(0xFF9CA3AF))
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return _NavItem(icon: Icons.person_outline, label: title);
  }
}

class _Expandable extends StatelessWidget {
  const _Expandable({required this.header, this.children = const []});
  final Widget header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [header, ...children],
    );
  }
}


