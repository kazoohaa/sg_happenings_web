import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);
  static const List<Color> _gradGreen = [Color(0xFFEEF8F2), Color(0xFFD1EBDC)];
  static const List<Color> _gradBlue = [Color(0xFFEDF8FC), Color(0xFFD6ECF4)];
  static const List<Color> _gradPurple = [Color(0xFFF2F1FD), Color(0xFFDFDDF5)];
  static const List<Color> _gradPink = [Color(0xFFFDECF4), Color(0xFFF8D6E4)];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: const [
          AppTopBar(),
          Expanded(
            child: Row(
              children: [
                AppSidebar(currentPage: Routes.dashboard),
                VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                Expanded(child: _MainArea()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MainArea extends StatelessWidget {
  const _MainArea();

  @override
  Widget build(BuildContext context) {
    return Container(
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
                fontSize: 30,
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
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 25,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: DashboardPage._brandRed,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const Text(
                            'Overview',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: FutureBuilder<Map<String, dynamic>>(
                          future: ApiService.get('dashboard/stats'),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(color: DashboardPage._brandRed),
                              );
                            }
                            if (snapshot.hasError) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    snapshot.error.toString().replaceFirst('Exception: ', ''),
                                    style: const TextStyle(color: Color(0xFF6B7280)),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            }
                            final d = snapshot.data ?? {};
                            final eventsCount = _asInt(d['events']);
                            final categoriesCount = _asInt(d['categories']);
                            final eventApprovals = _asInt(d['event_approvals']);
                            final pendingPosterApprovals = _asInt(d['pending_event_poster_approvals']);
                            return Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 260),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final cardWidth = (constraints.maxWidth - 14) / 2.0; // 2 cards per row, 1 gap
                                    return Wrap(
                                      spacing: 14,
                                      runSpacing: 14,
                                      children: [
                                        SizedBox(
                                          width: cardWidth,
                                          child: _OverviewCard(
                                            label: 'Pending Event Poster Approvals',
                                            count: pendingPosterApprovals,
                                            backgroundGradient: DashboardPage._gradGreen,
                                            icon: Icons.how_to_reg_outlined,
                                            onTap: () => context.go(Routes.eventPosterManagement),
                                          ),
                                        ),
                                        SizedBox(
                                          width: cardWidth,
                                          child: _OverviewCard(
                                            label: 'Categories',
                                            count: categoriesCount,
                                            backgroundGradient: DashboardPage._gradPurple,
                                            icon: Icons.category_outlined,
                                            onTap: () => context.go(Routes.categories),
                                          ),
                                        ),
                                        SizedBox(
                                          width: cardWidth,
                                          child: _OverviewCard(
                                            label: 'Pending Event Approvals',
                                            count: eventApprovals,
                                            backgroundGradient: DashboardPage._gradBlue,
                                            icon: Icons.how_to_reg_outlined,
                                            onTap: () => context.go(Routes.eventsVerification),
                                          ),
                                        ),
                                        SizedBox(
                                          width: cardWidth,
                                          child: _OverviewCard(
                                            label: 'Events',
                                            count: eventsCount,
                                            backgroundGradient: DashboardPage._gradPink,
                                            icon: Icons.event_outlined,
                                            onTap: () => context.go(Routes.events),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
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
    );
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.label,
    required this.count,
    required this.backgroundGradient,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final int count;
  final List<Color> backgroundGradient;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 132),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: backgroundGradient,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: Color(0xFF374151),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: Colors.white, size: 26),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



