import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _topBar = Color(0xFFF8F1E6);
  static const Color _sidebar = Color(0xFFF6F7F9);
  static const Color _contentBg = Color(0xFFF1F5FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          _Sidebar(),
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
      width: 200,
      color: DashboardPage._sidebar,
      child: Column(
        children: [
            const SizedBox(height: 72),
            _NavItem(
              icon: Icons.home_outlined,
              label: 'Home',
              selected: true,
            ),
            _SectionHeader('User Management'),
            _NavItem(icon: Icons.category_outlined, label: 'Categories'),
            _Expandable(
              header: const _NavItem(icon: Icons.event_outlined, label: 'Events'),
              children: const [SizedBox(height: 8)],
            ),
            _NavItem(icon: Icons.notifications_none, label: 'Notifications'),
        ],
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
                fit: BoxFit.contain,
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
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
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
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(icon, color: Colors.black54, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          if (label == 'Events')
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.expand_more, size: 18, color: Colors.black45),
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 18, color: Colors.black45),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
                const Icon(Icons.expand_more, size: 18, color: Colors.black45),
              ],
            ),
          ),
        ],
      ),
    );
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


