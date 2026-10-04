import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../components/empty_state.dart';
import '../../core/datetime_singapore.dart';
import '../../widgets/event_table_thumbnail.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);
  static const double _uiFontSize = 18;
  static const double _tableFontSize = 17;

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
                AppSidebar(currentPage: Routes.events),
                VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                Expanded(child: _EventsListMainArea()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _eventStatusLabel(String? raw) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return '—';
  return t[0].toUpperCase() + t.substring(1).toLowerCase();
}

class _EventsListMainArea extends StatefulWidget {
  const _EventsListMainArea();

  @override
  State<_EventsListMainArea> createState() => _EventsListMainAreaState();
}

class _EventsListMainAreaState extends State<_EventsListMainArea> {
  late Future<Map<String, dynamic>> _eventsFuture;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _vScroll = ScrollController();
  final ScrollController _hScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _eventsFuture = ApiService.get('events');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _vScroll.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  void _reloadEvents() {
    setState(() {
      _eventsFuture = ApiService.get('events');
    });
  }

  bool _looksLikeHttpUrl(String s) {
    final t = s.trim();
    return t.startsWith('http://') || t.startsWith('https://');
  }

  /// Avoids "Event ID-EV-01" when [rawId] already starts with `EV-` or `ID-`.
  String _eventDialogTitle(String? rawId) {
    final t = (rawId ?? '').trim();
    if (t.isEmpty) return 'Event ID —';
    var suffix = t;
    final lower = t.toLowerCase();
    if (lower.startsWith('id-')) {
      suffix = t.substring(3);
    } else if (lower.startsWith('ev-')) {
      suffix = t.substring(3);
    }
    return 'Event ID-${suffix.toLowerCase()}';
  }

  void _openEventDetails(BuildContext context, Map<String, dynamic> row) {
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

    String s(String key) => (row[key] ?? '').toString();

    showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (dialogContext) {
        Widget field(String label, String value, {bool isLink = false, bool isDescription = false}) {
          final v = value.trim().isEmpty ? '—' : value.trim();
          final TextStyle effectiveValueStyle =
              isDescription ? descriptionStyle : (isLink ? linkStyle : valueStyle);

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

        final startT = formatSingaporeDateTime(s('start_time'));
        final endT = formatSingaporeDateTime(s('end_time'));
        final createdT = formatSingaporeDateTime(s('created_at'));
        final updatedT = formatSingaporeDateTime(s('updated_at'));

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
                        child: Text(_eventDialogTitle(s('event_id')), style: titleStyle),
                      ),
                      Expanded(
                        child: Scrollbar(
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                field('Title', s('title')),
                                field('Description', s('description'), isDescription: true),
                                field('Poster Name', s('event_poster_name')),
                                field('Category', s('category_name')),
                                field(
                                  'Location',
                                  s('location'),
                                  isLink: _looksLikeHttpUrl(s('location')),
                                ),
                                field('Postal Code', s('postal_code')),
                                field('Start Time (SGT)', startT),
                                field('End Time (SGT)', endT),
                                field('Capacity', s('capacity')),
                                field('Status', _eventStatusLabel(s('status'))),
                                field('Created At (SGT)', createdT),
                                field('Updated At (SGT)', updatedT),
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

  Future<void> _deleteEvent(BuildContext context, String eventId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('This will permanently delete event "$eventId".'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: EventsPage._brandRed, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ApiService.delete('/events/$eventId');
      if (!mounted) return;
      _reloadEvents();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Event deleted')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            color: EventsPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb title
                  Row(
                    children: const [
                      Text(
                        'Events',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.chevron_right, size: 20, color: EventsPage._brandRed),
                      SizedBox(width: 8),
                      Text(
                        'Manage Events',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: EventsPage._brandRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Filter By
                  Container(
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
                                  color: EventsPage._brandRed,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const Text(
                                'Filter By',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              // Start Date
                              Expanded(
                                child: _InputBox(
                                  hint: 'Start Date',
                                  trailing: const Icon(Icons.calendar_today, size: 16, color: Color(0xFF9CA3AF)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // End Date
                              Expanded(
                                child: _InputBox(
                                  hint: 'End Date',
                                  trailing: const Icon(Icons.calendar_today, size: 16, color: Color(0xFF9CA3AF)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Category
                              Expanded(
                                child: _InputBox(
                                  hint: 'Category',
                                  trailing: const Icon(Icons.expand_more, size: 16, color: Color(0xFF9CA3AF)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: EventsPage._brandRed,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('Search'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // List of Events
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
                                    color: EventsPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'List of Events',
                                    style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                ),
                                _AddEventButton(
                                  onPressed: () async {
                                    final created = await context.push<bool>(Routes.addEvent);
                                    if (!mounted) return;
                                    _reloadEvents();
                                    if (created == true) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Event created')),
                                      );
                                    }
                                  },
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
                                      style: const TextStyle(fontSize: EventsPage._uiFontSize),
                                      decoration: InputDecoration(
                                        hintText: 'Type Search',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: EventsPage._uiFontSize,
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
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: EventsPage._uiFontSize,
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
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: EventsPage._brandRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 34),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                      textStyle: const TextStyle(
                                        fontSize: EventsPage._uiFontSize,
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
                                future: _eventsFuture,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(child: CircularProgressIndicator(color: Color(0xFFFD4A3A)));
                                  }
                                  if (snapshot.hasError) {
                                    return Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.error_outline, size: 48, color: Colors.grey[600]),
                                          const SizedBox(height: 16),
                                          Text(
                                            'Failed to load events',
                                            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            snapshot.error.toString().replaceFirst('Exception: ', ''),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                  final data = snapshot.data ?? {};
                                  final raw = (data['events'] as List?) ?? [];
                                  if (raw.isEmpty) {
                                    return Column(
                                      children: [
                                        // Keep column headers visible even when empty.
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
                                                    constraints: const BoxConstraints(minWidth: 2474),
                                                    child: _EventsTable(
                                                      rows: const [],
                                                      onEdit: (_) async {},
                                                      onDelete: (_) async {},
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
                                            subtitle: 'No events found yet.',
                                          ),
                                        ),
                                      ],
                                    );
                                  }
                                  final rows = raw.map<Map<String, dynamic>>((e) {
                                    final m = Map<String, dynamic>.from(e as Map);
                                    return {
                                      'event_id': (m['event_id'] ?? m['id'] ?? '').toString(),
                                      'event_poster_id': (m['event_poster_id'] ?? m['eventPosterID'] ?? '').toString(),
                                      'category_id': (m['category_id'] ?? m['categoryID'] ?? '').toString(),
                                      'category_ids': m['category_ids'] is List
                                          ? List<dynamic>.from(m['category_ids'] as List)
                                          : <dynamic>[],
                                      'event_poster_name': (m['event_poster_name'] ?? '').toString(),
                                      'category_name': (m['category_name'] ?? '').toString(),
                                      'title': (m['title'] ?? '').toString(),
                                      'description': (m['description'] ?? '').toString(),
                                      'location': (m['location'] ?? '').toString(),
                                      'postal_code': (m['postal_code'] ?? '').toString(),
                                      'start_time': (m['start_time'] ?? '').toString(),
                                      'end_time': (m['end_time'] ?? '').toString(),
                                      'capacity': (m['capacity'] ?? '').toString(),
                                      'status': (m['status'] ?? '').toString(),
                                      'created_at': (m['created_at'] ?? '').toString(),
                                      'updated_at': (m['updated_at'] ?? '').toString(),
                                      'media_urls': m['media_urls'] is List
                                          ? List<dynamic>.from(m['media_urls'] as List)
                                          : <dynamic>[],
                                    };
                                  }).toList()
                                    ..sort(
                                      (a, b) => (a['event_id'] ?? '')
                                          .toString()
                                          .compareTo((b['event_id'] ?? '').toString()),
                                    );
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
                                              final next = (_hScroll.offset - details.delta.dx)
                                                  .clamp(_hScroll.position.minScrollExtent, _hScroll.position.maxScrollExtent);
                                              _hScroll.jumpTo(next.toDouble());
                                            },
                                            child: SingleChildScrollView(
                                              controller: _hScroll,
                                              scrollDirection: Axis.horizontal,
                                              primary: false,
                                              physics: const ClampingScrollPhysics(),
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(minWidth: 2474),
                                                child: _EventsTable(
                                                  rows: rows,
                                                  onEdit: (row) async {
                                                    final saved = await context.push<bool>(
                                                      Routes.addEvent,
                                                      extra: row,
                                                    );
                                                    if (!mounted) return;
                                                    if (saved == true) _reloadEvents();
                                                  },
                                                  onDelete: (eventId) => _deleteEvent(context, eventId),
                                                  onOpenDetails: (row) => _openEventDetails(context, row),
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

class _InputBox extends StatelessWidget {
  const _InputBox({required this.hint, this.trailing});
  final String hint;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD1D5DB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: '',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
              ),
            ),
          ),
          if (trailing != null) Padding(padding: const EdgeInsets.only(right: 8), child: trailing!),
        ],
      ),
    );
  }
}

class _AddEventButton extends StatelessWidget {
  const _AddEventButton({required this.onPressed});

  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => onPressed(),
      style: OutlinedButton.styleFrom(
        foregroundColor: EventsPage._brandRed,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
        side: const BorderSide(color: EventsPage._brandRed, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontSize: EventsPage._uiFontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      icon: const Icon(Icons.event, size: 22),
      label: const Text('Add Event'),
    );
  }
}

class _EventsTable extends StatelessWidget {
  const _EventsTable({
    required this.rows,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenDetails,
  });
  final List<Map<String, dynamic>> rows;
  final Future<void> Function(Map<String, dynamic> row) onEdit;
  final Future<void> Function(String eventId) onDelete;
  final void Function(Map<String, dynamic> row) onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return Table(
      border: const TableBorder(
        horizontalInside: BorderSide(color: Color(0xFFE5E7EB)),
        bottom: BorderSide(color: Color(0xFFE5E7EB)),
      ),
      columnWidths: const {
        0: FixedColumnWidth(130), // Preview + header
        1: FixedColumnWidth(110),
        2: FixedColumnWidth(260), // Title
        3: FixedColumnWidth(340), // Description
        4: FixedColumnWidth(180), // Poster Name
        5: FixedColumnWidth(180), // Category Name
        6: FixedColumnWidth(260), // Location
        7: FixedColumnWidth(140), // Postal Code
        8: FixedColumnWidth(220), // Start Time
        9: FixedColumnWidth(220), // End Time
        10: FixedColumnWidth(120), // Capacity
        11: FixedColumnWidth(130), // Status
        12: FixedColumnWidth(190), // Created At
        13: FixedColumnWidth(140), // Actions
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
          ),
          children: const [
            _HeaderCell('Preview'),
            _HeaderCell('Event ID'),
            _HeaderCell('Title'),
            _HeaderCell('Description'),
            _HeaderCell('Poster Name'),
            _HeaderCell('Category Name'),
            _HeaderCell('Location'),
            _HeaderCell('Postal Code'),
            _HeaderCell('Start Time (SGT)'),
            _HeaderCell('End Time (SGT)'),
            _HeaderCell('Capacity'),
            _HeaderCell('Status'),
            _HeaderCell('Created At (SGT)'),
            _HeaderCell('Actions'),
          ],
        ),
        ...rows.map((r) => TableRow(
          decoration: const BoxDecoration(),
          children: [
            EventTableThumbnail(
              imageUrl: firstImageUrlFromMediaList(r['media_urls']),
              onTap: () => onOpenDetails(r),
            ),
            _Cell(r['event_id']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(r['title']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(r['description']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(r['event_poster_name']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(r['category_name']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(r['location']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(r['postal_code']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(formatSingaporeDateTime((r['start_time'] ?? '').toString()), onTap: () => onOpenDetails(r)),
            _Cell(formatSingaporeDateTime((r['end_time'] ?? '').toString()), onTap: () => onOpenDetails(r)),
            _Cell(r['capacity']?.toString() ?? '', onTap: () => onOpenDetails(r)),
            _Cell(_eventStatusLabel(r['status']?.toString()), onTap: () => onOpenDetails(r)),
            _Cell(formatSingaporeDateTime((r['created_at'] ?? '').toString()), onTap: () => onOpenDetails(r)),
            _EventActionsCell(
              eventId: (r['event_id'] ?? '').toString(),
              onEdit: () => onEdit(r),
              onDelete: () => onDelete((r['event_id'] ?? '').toString()),
            ),
          ],
        )),
      ],
    );
  }
}

class _EventActionsCell extends StatelessWidget {
  const _EventActionsCell({
    required this.eventId,
    required this.onEdit,
    required this.onDelete,
  });

  final String eventId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: eventId.isEmpty ? null : onEdit,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.edit, color: Color(0xFFFD4A3A), size: 18),
          ),
          IconButton(
            onPressed: eventId.isEmpty ? null : onDelete,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFD4A3A), size: 18),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: EventsPage._tableFontSize,
                color: Color(0xFF374151),
              ),
              maxLines: 2,
              softWrap: true,
            ),
          ),
          const Icon(Icons.expand_more, size: 16, color: Color(0xFF9CA3AF)),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text, {this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final display = text.isEmpty ? '—' : text;
    final content = Text(
      display,
      style: const TextStyle(fontSize: EventsPage._tableFontSize, color: Color(0xFF374151)),
      overflow: TextOverflow.ellipsis,
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: content,
      ),
    );
  }
}


