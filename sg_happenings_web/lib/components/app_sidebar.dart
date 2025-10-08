import 'package:flutter/material.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/user_management/user_management_page.dart';
import '../pages/event_poster_management/event_poster_management.dart';
import '../pages/categories/categories_page.dart';
import '../pages/events/events_page.dart';

class AppSidebar extends StatelessWidget {
  final String currentPage;
  
  const AppSidebar({
    super.key,
    required this.currentPage,
  });

  static const Color _sidebar = Color(0xFFF6F7F9);
  static const Color _iconGrey = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final bool _userMgmtExpanded =
        currentPage == 'user_management' || currentPage == 'event_poster_management';
    return Container(
      width: 240,
      color: _sidebar,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                selected: currentPage == 'dashboard',
                onTap: () {
                  if (currentPage != 'dashboard') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DashboardPage(),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
              _NavItem(
                icon: Icons.person_outline,
                label: 'User Management',
                selected: currentPage == 'user_management',
                hasDropdown: true,
                onTap: () {
                  if (currentPage != 'user_management') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserManagementPage(),
                      ),
                    );
                  }
                },
              ),
              if (_userMgmtExpanded) ...[
                _NavItem(
                  icon: Icons.people_outline,
                  label: 'Manage Users',
                  selected: currentPage == 'user_management',
                  isSubItem: true,
                  onTap: () {
                    if (currentPage != 'user_management') {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserManagementPage(),
                        ),
                      );
                    }
                  },
                ),
                _NavItem(
                  icon: Icons.description_outlined,
                  label: 'Event Poster Verification',
                  selected: currentPage == 'event_poster_management',
                  isSubItem: true,
                  onTap: () {
                    if (currentPage != 'event_poster_management') {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EventPosterManagementPage(),
                        ),
                      );
                    }
                  },
                ),
              ],
              _NavItem(
                icon: Icons.category_outlined,
                label: 'Categories',
                selected: currentPage == 'categories',
                onTap: () {
                  if (currentPage != 'categories') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CategoriesPage(),
                      ),
                    );
                  }
                },
              ),
              _Expandable(
                header: _NavItem(
                  icon: Icons.event_outlined,
                  label: 'Events',
                  selected: currentPage == 'events',
                  onTap: () {
        if (currentPage != 'events') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const EventsPage(),
            ),
          );
        }
                  },
                ),
                children: const [SizedBox(height: 8)],
              ),
              _NavItem(
                icon: Icons.notifications_none,
                label: 'Notifications',
                selected: currentPage == 'notifications',
                onTap: () {
                  // TODO: Navigate to Notifications page
                  _showComingSoonDialog(context, 'Notifications');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoonDialog(BuildContext context, String pageName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('$pageName Coming Soon'),
          content: Text('The $pageName page is currently under development.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.hasDropdown = false,
    this.isSubItem = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool hasDropdown;
  final bool isSubItem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = selected ? Colors.white : Colors.transparent;
    final Color subItemBg = isSubItem && selected ? const Color(0xFFF3F4F6) : Colors.transparent;
    final List<BoxShadow> shadows = selected && !isSubItem
        ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ]
        : const [];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        margin: EdgeInsets.symmetric(
          horizontal: isSubItem ? 24 : 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSubItem ? subItemBg : bg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: shadows,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: AppSidebar._iconGrey,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (hasDropdown)
                const Icon(
                  Icons.expand_more,
                  size: 18,
                  color: Color(0xFF9CA3AF),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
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
