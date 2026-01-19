import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/router/routes.dart';

class AppSidebar extends StatefulWidget {
  final String currentPage;

  const AppSidebar({
    super.key,
    required this.currentPage,
  });

  static const Color _sidebar = Color(0xFFFFFFFF);
  static const Color _iconGrey = Color(0xFF6B7280);

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  late final List<_SidebarEntry> _items;
  late final Set<String> _expandedLabels;

  @override
  void initState() {
    super.initState();
    _items = [
      _SidebarEntry(
        icon: Icons.home_outlined,
        label: 'Home',
        route: Routes.dashboard,
      ),
      _SidebarEntry(
        icon: Icons.person_outline,
        label: 'User Management',
        route: Routes.userManagement,
        children: [
          _SidebarEntry(
            icon: Icons.people_outline,
            label: 'Manage Users',
            route: Routes.userManagement,
          ),
          _SidebarEntry(
            icon: Icons.description_outlined,
            label: 'Event Poster Verification',
            route: Routes.eventPosterManagement,
          ),
        ],
      ),
      _SidebarEntry(
        icon: Icons.category_outlined,
        label: 'Categories',
        route: Routes.categories,
      ),
      _SidebarEntry(
        icon: Icons.event_outlined,
        label: 'Events',
        route: Routes.events,
      ),
      _SidebarEntry(
        icon: Icons.notifications_none,
        label: 'Notifications',
        route: Routes.notifications,
      ),
    ];
    _expandedLabels = _labelsForRoute(widget.currentPage).toSet();
  }

  @override
  void didUpdateWidget(covariant AppSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPage != widget.currentPage) {
      final labels = _labelsForRoute(widget.currentPage);
      if (!_expandedLabels.containsAll(labels)) {
        setState(() {
          _expandedLabels.addAll(labels);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: AppSidebar._sidebar,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              ..._buildMenu(_items),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMenu(List<_SidebarEntry> entries, {int depth = 0}) {
    final List<Widget> widgets = [];
    for (final entry in entries) {
      final bool hasChildren = entry.children.isNotEmpty;
      final bool isExpanded = hasChildren && _expandedLabels.contains(entry.label);
      final bool selected = entry.route == widget.currentPage;

      widgets.add(
        _NavItem(
          icon: entry.icon,
          label: entry.label,
          selected: selected,
          hasDropdown: hasChildren,
          isExpanded: isExpanded,
          isSubItem: depth > 0,
          onTap: () => _handleTap(entry),
          onToggle: hasChildren ? () => _toggle(entry.label) : null,
        ),
      );

      if (hasChildren && isExpanded) {
        widgets.addAll(_buildMenu(entry.children, depth: depth + 1));
      }

      widgets.add(const SizedBox(height: 8));
    }
    return widgets;
  }

  void _handleTap(_SidebarEntry entry) {
    if (entry.route != null && entry.route != widget.currentPage) {
      context.go(entry.route!);
    }
    if (entry.children.isNotEmpty) {
      setState(() {
        _expandedLabels.add(entry.label);
      });
    }
  }

  void _toggle(String label) {
    setState(() {
      if (_expandedLabels.contains(label)) {
        _expandedLabels.remove(label);
      } else {
        _expandedLabels.add(label);
      }
    });
  }

  List<String> _labelsForRoute(String route) {
    final Set<String> labels = {};
    for (final entry in _items) {
      _collectParents(entry, route, labels);
    }
    return labels.toList();
  }

  bool _collectParents(_SidebarEntry entry, String route, Set<String> labels) {
    bool contains = entry.route == route;
    for (final child in entry.children) {
      if (_collectParents(child, route, labels)) {
        labels.add(entry.label);
        contains = true;
      }
    }
    return contains;
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.hasDropdown = false,
    this.isExpanded = false,
    this.isSubItem = false,
    this.onTap,
    this.onToggle,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool hasDropdown;
  final bool isExpanded;
  final bool isSubItem;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isSubItem = widget.isSubItem;
    final bool selected = widget.selected;

    // Card-like background similar to the reference screenshot.
    final Color baseBg = selected ? const Color(0xFFEFEFF0) : Colors.white;
    final Color hoverBg = const Color(0xFFF3F4F6);
    final Color effectiveBg = _isHovered && !selected ? hoverBg : baseBg;

    final Color subItemBg =
        isSubItem && selected ? const Color(0xFFF3F4F6) : Colors.transparent;

    // Flatter look – very subtle elevation only when selected.
    final List<BoxShadow> shadows = selected && !isSubItem
        ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ]
        : const [];

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          height: 52,
          margin: EdgeInsets.symmetric(
            horizontal: isSubItem ? 28 : 16,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: isSubItem ? subItemBg : effectiveBg,
            // Rounded like the example (not fully pill).
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected || _isHovered
                  ? const Color(0xFFE0E3E7)
                  : const Color(0xFFE5E7EB),
            ),
            boxShadow: shadows,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: AppSidebar._iconGrey,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (widget.hasDropdown)
                  GestureDetector(
                    onTap: widget.onToggle ?? widget.onTap,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedRotation(
                      turns: widget.isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.expand_more,
                        size: 18,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarEntry {
  const _SidebarEntry({
    required this.icon,
    required this.label,
    this.route,
    this.children = const [],
  });

  final IconData icon;
  final String label;
  final String? route;
  final List<_SidebarEntry> children;
}
