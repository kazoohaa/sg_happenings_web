import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../components/empty_state.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class EventPosterHistoryPage extends StatelessWidget {
  const EventPosterHistoryPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);
  static const double _uiFontSize = 18;
  static const double _tableFontSize = 17;

  static const Color _statusApproved = Color(0xFF10B981);
  static const Color _statusRejected = Color(0xFFEF4444);

  /// Green for Approved, red for Rejected; neutral otherwise.
  static Color statusColorForDisplay(String displayStatus) {
    final t = displayStatus.trim().toLowerCase();
    if (t == 'approved') return _statusApproved;
    if (t == 'rejected') return _statusRejected;
    return const Color(0xFF374151);
  }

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
                AppSidebar(currentPage: Routes.eventPosterManagement),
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
    return const _HistoryMainArea();
  }
}

class _HistoryMainArea extends StatefulWidget {
  const _HistoryMainArea();

  @override
  State<_HistoryMainArea> createState() => _HistoryMainAreaState();
}

class _HistoryMainAreaState extends State<_HistoryMainArea> {
  late Future<Map<String, dynamic>> _appsFuture;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _vScroll = ScrollController();
  final ScrollController _hScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _appsFuture = ApiService.get('event-posters');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _vScroll.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  String _capitalizeFirst(String s) {
    final t = s.trim();
    if (t.isEmpty) return '';
    final lower = t.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  /// Display name only; API provides `reviewer_name` for the reviewer user.
  String _reviewedByLine(Map<String, String> row) {
    return (row['reviewer_name'] ?? '').trim();
  }

  /// Normalize API values like `reject` for display.
  String _displayStatus(String raw) {
    final t = raw.trim().toLowerCase();
    if (t == 'reject') return 'Rejected';
    return _capitalizeFirst(raw);
  }

  void _openDetails(BuildContext context, Map<String, String> row) {
    showDialog<void>(
      context: context,
      builder: (context) {
        Widget field(String label, String value, {bool isLink = false, Color? valueColor}) {
          final v = value.trim().isEmpty ? '-' : value.trim();
          final Color bodyColor;
          if (isLink) {
            bodyColor = const Color(0xFF2563EB);
          } else if (valueColor != null) {
            bodyColor = valueColor;
          } else {
            bodyColor = const Color(0xFF111827);
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 6),
                isLink
                    ? SelectableText(
                        v,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2563EB),
                          decoration: TextDecoration.underline,
                        ),
                      )
                    : SelectableText(
                        v,
                        style: TextStyle(fontSize: 14, color: bodyColor, fontWeight: valueColor != null ? FontWeight.w600 : null),
                      ),
              ],
            ),
          );
        }

        return AlertDialog(
          title: Text(
            'Application ${row['id'] ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  field('Name', row['name'] ?? ''),
                  field('Email', row['email'] ?? '', isLink: true),
                  field('Organization', row['organization'] ?? ''),
                  field('Website', row['website'] ?? '', isLink: true),
                  field('Description', row['description'] ?? ''),
                  field('Created On', row['created_on'] ?? ''),
                  field(
                    'Status',
                    row['status'] ?? '',
                    valueColor: EventPosterHistoryPage.statusColorForDisplay(row['status'] ?? ''),
                  ),
                  field('Reviewed On', row['reviewed_on'] ?? ''),
                  field('Reviewed by', _reviewedByLine(row)),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            color: EventPosterHistoryPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back, color: Color(0xFF374151)),
                      ),
                      const Text(
                        'User Management',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, color: EventPosterHistoryPage._brandRed, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Verify Event Posters',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: EventPosterHistoryPage._brandRed,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, color: EventPosterHistoryPage._brandRed, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'History',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: EventPosterHistoryPage._brandRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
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
                                    color: EventPosterHistoryPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'Event Poster History',
                                    style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 52,
                                    child: TextField(
                                      controller: _searchController,
                                      style: const TextStyle(fontSize: EventPosterHistoryPage._uiFontSize),
                                      decoration: InputDecoration(
                                        hintText: 'Type Search',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: EventPosterHistoryPage._uiFontSize,
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: Color(0xFF9CA3AF)),
                                        ),
                                        suffixIcon: const Padding(
                                          padding: EdgeInsets.only(right: 10),
                                          child: Icon(Icons.search, color: Color(0xFF111827), size: 22),
                                        ),
                                        suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                SizedBox(
                                  height: 52,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF374151),
                                      backgroundColor: const Color(0xFFF3F4F6),
                                      padding: const EdgeInsets.symmetric(horizontal: 30),
                                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      textStyle: const TextStyle(
                                        fontSize: EventPosterHistoryPage._uiFontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    child: const Text('Clear'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: () => setState(() {}),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: EventPosterHistoryPage._brandRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 34),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      elevation: 0,
                                      textStyle: const TextStyle(
                                        fontSize: EventPosterHistoryPage._uiFontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    child: const Text('Search'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: FutureBuilder<Map<String, dynamic>>(
                                future: _appsFuture,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(color: EventPosterHistoryPage._brandRed),
                                    );
                                  }
                                  if (snapshot.hasError) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 24),
                                        child: Text(
                                          snapshot.error.toString().replaceFirst('Exception: ', ''),
                                          style: const TextStyle(color: Color(0xFF6B7280)),
                                        ),
                                      ),
                                    );
                                  }

                                  final data = snapshot.data ?? {};
                                  final raw = (data['event_posters'] as List?) ?? [];

                                  bool isHistoryStatus(String s) {
                                    final t = s.toLowerCase().trim();
                                    return t == 'approved' || t == 'rejected' || t == 'reject';
                                  }

                                  final history = raw
                                      .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
                                      .where((m) => isHistoryStatus((m['status'] ?? '').toString()))
                                      .toList();

                                  final q = _searchController.text.trim().toLowerCase();
                                  final filtered = q.isEmpty
                                      ? history
                                      : history.where((m) {
                                          final hay = [
                                            m['name'],
                                            m['email'],
                                            m['organization'],
                                            m['website'],
                                            m['description'],
                                            m['status'],
                                            m['reviewed_on'],
                                            m['reviewed_by'],
                                            m['reviewer_name'],
                                          ].join(' ').toLowerCase();
                                          return hay.contains(q);
                                        }).toList();

                                  final rows = filtered.map<Map<String, String>>((m) {
                                    return {
                                      'id': (m['id'] ?? '').toString(),
                                      'name': (m['name'] ?? '').toString(),
                                      'email': (m['email'] ?? '').toString(),
                                      'organization': (m['organization'] ?? '').toString(),
                                      'website': (m['website'] ?? '').toString(),
                                      'description': (m['description'] ?? '').toString(),
                                      'created_on': (m['created_on'] ?? '').toString(),
                                      'status': _displayStatus((m['status'] ?? '').toString()),
                                      'reviewed_on': (m['reviewed_on'] ?? '').toString(),
                                      'reviewed_by': (m['reviewed_by'] ?? '').toString(),
                                      'reviewer_name': (m['reviewer_name'] ?? '').toString(),
                                    };
                                  }).toList();

                                  if (rows.isEmpty) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        SizedBox(
                                          height: 76,
                                          child: ScrollConfiguration(
                                            behavior: ScrollConfiguration.of(context).copyWith(
                                              dragDevices: {
                                                PointerDeviceKind.mouse,
                                                PointerDeviceKind.touch,
                                                PointerDeviceKind.trackpad,
                                              },
                                            ),
                                            child: Scrollbar(
                                              controller: _hScroll,
                                              thumbVisibility: true,
                                              notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                                              child: GestureDetector(
                                                behavior: HitTestBehavior.opaque,
                                                onHorizontalDragUpdate: (details) {
                                                  if (!_hScroll.hasClients) return;
                                                  final next = (_hScroll.offset - details.delta.dx).clamp(
                                                    _hScroll.position.minScrollExtent,
                                                    _hScroll.position.maxScrollExtent,
                                                  );
                                                  _hScroll.jumpTo(next.toDouble());
                                                },
                                                child: SingleChildScrollView(
                                                  controller: _hScroll,
                                                  scrollDirection: Axis.horizontal,
                                                  primary: false,
                                                  physics: const ClampingScrollPhysics(),
                                                  child: ConstrainedBox(
                                                    constraints: const BoxConstraints(minWidth: 2000),
                                                    child: _EventPosterHistoryTable(
                                                      rows: const [],
                                                      onOpenDetails: (_) {},
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const Expanded(
                                          child: EmptyState(
                                            title: 'Nothing to see here',
                                            subtitle:
                                                'No approved or rejected event poster applications yet. Pending items stay on Verify Event Posters.',
                                          ),
                                        ),
                                      ],
                                    );
                                  }

                                  return ScrollConfiguration(
                                    behavior: ScrollConfiguration.of(context).copyWith(
                                      dragDevices: {
                                        PointerDeviceKind.mouse,
                                        PointerDeviceKind.touch,
                                        PointerDeviceKind.trackpad,
                                      },
                                    ),
                                    child: Scrollbar(
                                      controller: _vScroll,
                                      thumbVisibility: true,
                                      child: SingleChildScrollView(
                                        controller: _vScroll,
                                        primary: false,
                                        child: Scrollbar(
                                          controller: _hScroll,
                                          thumbVisibility: true,
                                          notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onHorizontalDragUpdate: (details) {
                                              if (!_hScroll.hasClients) return;
                                              final next = (_hScroll.offset - details.delta.dx).clamp(
                                                _hScroll.position.minScrollExtent,
                                                _hScroll.position.maxScrollExtent,
                                              );
                                              _hScroll.jumpTo(next.toDouble());
                                            },
                                            child: SingleChildScrollView(
                                              controller: _hScroll,
                                              scrollDirection: Axis.horizontal,
                                              primary: false,
                                              physics: const ClampingScrollPhysics(),
                                              child: ConstrainedBox(
                                                constraints: const BoxConstraints(minWidth: 2000),
                                                child: _EventPosterHistoryTable(
                                                  rows: rows,
                                                  onOpenDetails: (row) => _openDetails(context, row),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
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
}

class _EventPosterHistoryTable extends StatelessWidget {
  const _EventPosterHistoryTable({required this.rows, required this.onOpenDetails});

  final List<Map<String, String>> rows;
  final ValueChanged<Map<String, String>> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return Table(
      border: const TableBorder(
        horizontalInside: BorderSide(color: Color(0xFFE5E7EB)),
        bottom: BorderSide(color: Color(0xFFE5E7EB)),
      ),
      columnWidths: const {
        0: FixedColumnWidth(170), // Application ID
        1: FixedColumnWidth(220), // Name
        2: FixedColumnWidth(280), // Email
        3: FixedColumnWidth(240), // Organization
        4: FixedColumnWidth(240), // Website
        5: FixedColumnWidth(320), // Description
        6: FixedColumnWidth(170), // Created On
        7: FixedColumnWidth(160), // Status
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
          children: const [
            _TableHeaderCell('Application ID'),
            _TableHeaderCell('Name'),
            _TableHeaderCell('Email'),
            _TableHeaderCell('Organization'),
            _TableHeaderCell('Website'),
            _TableHeaderCell('Description'),
            _TableHeaderCell('Created On'),
            _TableHeaderCell('Status'),
          ],
        ),
        ...rows.map(
          (r) => TableRow(
            decoration: const BoxDecoration(),
            children: [
              _TableCell(r['id'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['name'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['email'] ?? '', isLink: true, onTap: () => onOpenDetails(r)),
              _TableCell(r['organization'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['website'] ?? '', isLink: true, onTap: () => onOpenDetails(r)),
              _TableCell(r['description'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['created_on'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(
                r['status'] ?? '',
                isStatus: true,
                onTap: () => onOpenDetails(r),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableHeaderCell extends StatelessWidget {
  final String text;

  const _TableHeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: EventPosterHistoryPage._tableFontSize,
                color: Color(0xFF374151),
              ),
              maxLines: 2,
              softWrap: true,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF9CA3AF)),
        ],
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell(
    this.text, {
    this.isLink = false,
    this.isStatus = false,
    this.onTap,
  });

  final String text;
  final bool isLink;
  final bool isStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (isLink) {
      content = Text(
        text,
        style: const TextStyle(
          color: Color(0xFF2563EB),
          fontSize: EventPosterHistoryPage._tableFontSize,
          decoration: TextDecoration.underline,
        ),
        overflow: TextOverflow.ellipsis,
      );
    } else if (isStatus) {
      content = Text(
        text,
        style: TextStyle(
          fontSize: EventPosterHistoryPage._tableFontSize,
          color: EventPosterHistoryPage.statusColorForDisplay(text),
          fontWeight: FontWeight.w600,
        ),
        overflow: TextOverflow.ellipsis,
      );
    } else {
      content = Text(
        text,
        style: const TextStyle(
          fontSize: EventPosterHistoryPage._tableFontSize,
          color: Color(0xFF374151),
        ),
        overflow: TextOverflow.ellipsis,
      );
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: content,
      ),
    );
  }
}
