import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../components/empty_state.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

/// Approved and rejected [event_applications] only (see API `history_only`).
class EventsVerificationHistoryPage extends StatelessWidget {
  const EventsVerificationHistoryPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);
  static const double _uiFontSize = 18;
  static const double _tableFontSize = 17;

  static const Color _statusApproved = Color(0xFF10B981);
  static const Color _statusRejected = Color(0xFFEF4444);

  static Color statusColor(String rawLower) {
    final t = rawLower.trim().toLowerCase();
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
                AppSidebar(currentPage: Routes.eventsVerification),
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

class _MainArea extends StatefulWidget {
  const _MainArea();

  @override
  State<_MainArea> createState() => _MainAreaState();
}

class _MainAreaState extends State<_MainArea> {
  late Future<Map<String, dynamic>> _appsFuture;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _vScroll = ScrollController();
  final ScrollController _hScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _appsFuture = ApiService.get('event-applications?history_only=true');
  }

  String _capitalizeFirst(String s) {
    final t = s.trim();
    if (t.isEmpty) return '';
    final lower = t.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  bool _looksLikeHttpUrl(String s) {
    final t = s.trim();
    return t.startsWith('http://') || t.startsWith('https://');
  }

  String _applicationDialogTitle(String? rawId) {
    final t = (rawId ?? '').trim();
    if (t.isEmpty) return 'Application ID —';
    var suffix = t;
    final lower = t.toLowerCase();
    if (lower.startsWith('id-')) {
      suffix = t.substring(3);
    }
    return 'Application ID-${suffix.toLowerCase()}';
  }

  void _openDetails(BuildContext context, Map<String, String> row) {
    const dialogBg = Color(0xFFF1F0F6);
    const dialogBorder = Color(0xFFC9C4D8);
    const titleStyle = TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: Color(0xFF374151),
      height: 1.25,
    );
    const labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Color(0xFF4B5563),
      letterSpacing: 0.2,
    );
    const valueStyle = TextStyle(
      fontSize: 15,
      color: Color(0xFF1F2937),
      height: 1.5,
    );
    const linkStyle = TextStyle(
      fontSize: 15,
      color: Color(0xFF2563EB),
      decoration: TextDecoration.underline,
      height: 1.5,
    );
    const descriptionStyle = TextStyle(
      fontSize: 15,
      color: Color(0xFF1F2937),
      height: 1.55,
    );
    const closePurple = Color(0xFF7C3AED);

    showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (dialogContext) {
        Widget field(String label, String value, {bool isLink = false, bool isDescription = false, Color? valueColor}) {
          final v = value.trim().isEmpty ? '—' : value.trim();
          final TextStyle effectiveValueStyle = isDescription
              ? descriptionStyle
              : (isLink
                  ? linkStyle
                  : (valueColor != null
                      ? valueStyle.copyWith(color: valueColor, fontWeight: FontWeight.w600)
                      : valueStyle));

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                const SizedBox(height: 8),
                SelectableText(
                  v,
                  style: effectiveValueStyle,
                ),
              ],
            ),
          );
        }

        final statusRaw = (row['reviewed_status_raw'] ?? '').toString();

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 720,
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.88,
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: dialogBg,
                    border: Border.all(color: dialogBorder, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 28, 28, 8),
                        child: Text(_applicationDialogTitle(row['id']), style: titleStyle),
                      ),
                      Expanded(
                        child: Scrollbar(
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                field('Event Poster', row['event_poster_name'] ?? ''),
                                field('Category', row['category_name'] ?? ''),
                                field('Title', row['title'] ?? ''),
                                field('Description', row['description'] ?? '', isDescription: true),
                                field(
                                  'Location',
                                  row['location'] ?? '',
                                  isLink: _looksLikeHttpUrl(row['location'] ?? ''),
                                ),
                                field(
                                  'Start DateTime',
                                  _formatEventApplicationDateTime(row['start_datetime'] ?? ''),
                                ),
                                field(
                                  'End DateTime',
                                  _formatEventApplicationDateTime(row['end_datetime'] ?? ''),
                                ),
                                field('Capacity', row['capacity'] ?? ''),
                                field(
                                  'Reviewed Status',
                                  row['reviewed_status'] ?? '',
                                  valueColor: EventsVerificationHistoryPage.statusColor(statusRaw),
                                ),
                                field('Created On', row['created_on'] ?? ''),
                                field('Reviewed On', row['reviewed_on'] ?? ''),
                                field('Reviewed by', row['reviewed_by'] ?? ''),
                                field('Admin remarks', row['admin_remarks'] ?? '', isDescription: true),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: closePurple,
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: const Text('Close'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _vScroll.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: EventsVerificationHistoryPage._contentBg,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(Routes.eventsVerification);
                    }
                  },
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF374151)),
                ),
                const Text(
                  'Events',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: EventsVerificationHistoryPage._brandRed, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Events Verification',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: EventsVerificationHistoryPage._brandRed,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: EventsVerificationHistoryPage._brandRed, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'History',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: EventsVerificationHistoryPage._brandRed,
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
                      color: Colors.black.withValues(alpha: 0.04),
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
                              color: EventsVerificationHistoryPage._brandRed,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Approved & rejected applications',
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
                                style: const TextStyle(fontSize: EventsVerificationHistoryPage._uiFontSize),
                                decoration: InputDecoration(
                                  hintText: 'Type Search',
                                  hintStyle: const TextStyle(
                                    color: Color(0xFF9CA3AF),
                                    fontSize: EventsVerificationHistoryPage._uiFontSize,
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
                                  fontSize: EventsVerificationHistoryPage._uiFontSize,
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
                                backgroundColor: EventsVerificationHistoryPage._brandRed,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 34),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 0,
                                textStyle: const TextStyle(
                                  fontSize: EventsVerificationHistoryPage._uiFontSize,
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
                                child: CircularProgressIndicator(color: EventsVerificationHistoryPage._brandRed),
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
                            final data = snapshot.data ?? {};
                            final raw = (data['event_applications'] as List?) ?? [];
                            final list = raw.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map)).toList();
                            final q = _searchController.text.trim().toLowerCase();
                            final filtered = q.isEmpty
                                ? list
                                : list.where((m) {
                                    final hay = [
                                      m['id'],
                                      m['event_poster_name'],
                                      m['category_name'],
                                      m['title'],
                                      m['description'],
                                      m['location'],
                                      m['reviewed_status'],
                                      m['reviewed_on'],
                                      m['admin_remarks'],
                                      m['reviewed_by'],
                                    ].join(' ').toLowerCase();
                                    return hay.contains(q);
                                  }).toList();

                            final rows = filtered.map<Map<String, String>>((m) {
                              final rawStatus = (m['reviewed_status'] ?? '').toString();
                              return {
                                'id': (m['id'] ?? '').toString(),
                                'event_poster_name': (m['event_poster_name'] ?? '').toString(),
                                'category_name': (m['category_name'] ?? '').toString(),
                                'title': (m['title'] ?? '').toString(),
                                'description': (m['description'] ?? '').toString(),
                                'location': (m['location'] ?? '').toString(),
                                'start_datetime': (m['start_datetime'] ?? '').toString(),
                                'end_datetime': (m['end_datetime'] ?? '').toString(),
                                'capacity': (m['capacity'] ?? '').toString(),
                                'reviewed_status': _capitalizeFirst(rawStatus),
                                'reviewed_status_raw': rawStatus,
                                'created_on': (m['created_on'] ?? '').toString(),
                                'reviewed_on': (m['reviewed_on'] ?? '').toString(),
                                'reviewed_by': (m['reviewed_by'] ?? '').toString(),
                                'admin_remarks': (m['admin_remarks'] ?? '').toString(),
                              };
                            }).toList();

                            final table = ScrollConfiguration(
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
                                          constraints: const BoxConstraints(minWidth: 2040),
                                          child: _HistoryTable(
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
                                              constraints: const BoxConstraints(minWidth: 2040),
                                              child: _HistoryTable(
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
                                      subtitle: 'No approved or rejected event applications yet.',
                                    ),
                                  ),
                                ],
                              );
                            }

                            return table;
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
}

class _HistoryTable extends StatelessWidget {
  const _HistoryTable({
    required this.rows,
    required this.onOpenDetails,
  });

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
        0: FixedColumnWidth(180),
        1: FixedColumnWidth(180),
        2: FixedColumnWidth(160),
        3: FixedColumnWidth(300),
        4: FixedColumnWidth(340),
        5: FixedColumnWidth(240),
        6: FixedColumnWidth(210),
        7: FixedColumnWidth(210),
        8: FixedColumnWidth(120),
        9: FixedColumnWidth(140),
        10: FixedColumnWidth(170),
        11: FixedColumnWidth(170),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
          children: const [
            _HeaderCell('Event Application ID'),
            _HeaderCell('Event Poster'),
            _HeaderCell('Category'),
            _HeaderCell('Title'),
            _HeaderCell('Description'),
            _HeaderCell('Location'),
            _HeaderCell('Start DateTime'),
            _HeaderCell('End DateTime'),
            _HeaderCell('Capacity'),
            _HeaderCell('Reviewed Status'),
            _HeaderCell('Created On'),
            _HeaderCell('Reviewed On'),
          ],
        ),
        ...rows.map(
          (r) => TableRow(
            decoration: const BoxDecoration(),
            children: [
              _TableCell(r['id'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['event_poster_name'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['category_name'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['title'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['description'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['location'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(
                _formatEventApplicationDateTime(r['start_datetime'] ?? ''),
                onTap: () => onOpenDetails(r),
              ),
              _TableCell(
                _formatEventApplicationDateTime(r['end_datetime'] ?? ''),
                onTap: () => onOpenDetails(r),
              ),
              _TableCell(r['capacity'] ?? '', onTap: () => onOpenDetails(r)),
              _StatusCell(
                display: r['reviewed_status'] ?? '',
                rawLower: (r['reviewed_status_raw'] ?? '').toLowerCase(),
                onTap: () => onOpenDetails(r),
              ),
              _TableCell(r['created_on'] ?? '', onTap: () => onOpenDetails(r)),
              _TableCell(r['reviewed_on'] ?? '', onTap: () => onOpenDetails(r)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({
    required this.display,
    required this.rawLower,
    required this.onTap,
  });

  final String display;
  final String rawLower;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = display.isEmpty ? '—' : display;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          text,
          style: TextStyle(
            fontSize: EventsVerificationHistoryPage._tableFontSize,
            color: EventsVerificationHistoryPage.statusColor(rawLower),
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell(this.text, {this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final display = text.isEmpty ? '—' : text;
    final content = Text(
      display,
      style: const TextStyle(
        fontSize: EventsVerificationHistoryPage._tableFontSize,
        color: Color(0xFF374151),
      ),
      overflow: TextOverflow.ellipsis,
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: content,
      ),
    );
  }
}

String _formatEventApplicationDateTime(String iso) {
  if (iso.isEmpty) return '—';
  try {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final m = months[d.month - 1];
    return '${d.day} $m ${d.year}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  } catch (_) {
    return iso;
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text);
  final String text;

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
                fontSize: EventsVerificationHistoryPage._tableFontSize,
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
