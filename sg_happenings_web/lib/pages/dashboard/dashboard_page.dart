import 'package:flutter/material.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          AppSidebar(currentPage: Routes.dashboard),
          VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          Expanded(child: _MainArea()),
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
        const AppTopBar(),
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
                      color: Color(0xFF111827),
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
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Overview title with red bar
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 20,
                                  margin: const EdgeInsets.only(right: 12),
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
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Three stat cards
                            Expanded(
                              child: FutureBuilder<Map<String, dynamic>>(
                                future: Future.wait([
                                  ApiService.get('notifications'),
                                  ApiService.get('events'),
                                  ApiService.get('categories'),
                                  ApiService.get('event-posters'),
                                ]).then((list) => {
                                      'notifications': list[0],
                                      'events': list[1],
                                      'categories': list[2],
                                      'event_posters': list[3],
                                    }),
                                builder: (context, snapshot) {
                                  final notifCount = _count(snapshot.data?['notifications'], 'notifications');
                                  final eventsCount = _count(snapshot.data?['events'], 'events');
                                  final categoriesCount = _count(snapshot.data?['categories'], 'categories');
                                  final pendingApprovals = _pendingEventPosterCount(snapshot.data?['event_posters']);
                                  return Align(
                                    alignment: Alignment.topCenter,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxHeight: 100),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: _OverviewCard(
                                              label: 'Notifications',
                                              count: notifCount,
                                              backgroundColor: const Color(0xFFE8F5E9),
                                              icon: Icons.campaign_outlined,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: _OverviewCard(
                                              label: 'Events',
                                              count: eventsCount,
                                              backgroundColor: const Color(0xFFE3F2FD),
                                              icon: Icons.event_outlined,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: _OverviewCard(
                                              label: 'Categories',
                                              count: categoriesCount,
                                              backgroundColor: const Color(0xFFF3E5F5),
                                              icon: Icons.category_outlined,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: _OverviewCard(
                                              label: 'Pending Approvals',
                                              count: pendingApprovals,
                                              backgroundColor: const Color(0xFFFFF3E0),
                                              icon: Icons.how_to_reg_outlined,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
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

  static int _count(dynamic data, String key) {
    if (data == null || data is! Map) return 0;
    final list = data[key];
    if (list == null || list is! List) return 0;
    return list.length;
  }

  static int _pendingEventPosterCount(dynamic data) {
    if (data == null || data is! Map) return 0;
    final count = data['pending_count'];
    if (count is int) return count;
    final list = data['event_posters'];
    if (list == null || list is! List) return 0;
    return list.where((e) => e is Map && (e['status'] == 'pending')).length;
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.label,
    required this.count,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final int count;
  final Color backgroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF374151),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



