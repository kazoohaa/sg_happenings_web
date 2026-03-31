import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          const AppSidebar(currentPage: Routes.events),
          const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          const Expanded(child: _EventsListMainArea()),
        ],
      ),
    );
  }
}

class _EventsListMainArea extends StatefulWidget {
  const _EventsListMainArea();

  @override
  State<_EventsListMainArea> createState() => _EventsListMainAreaState();
}

class _EventsListMainAreaState extends State<_EventsListMainArea> {
  late Future<Map<String, dynamic>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _eventsFuture = ApiService.get('events');
  }

  void _reloadEvents() {
    setState(() {
      _eventsFuture = ApiService.get('events');
    });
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
        const AppTopBar(),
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
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.chevron_right, size: 20, color: EventsPage._brandRed),
                      SizedBox(width: 8),
                      Text(
                        'List of Events',
                        style: TextStyle(
                          fontSize: 18,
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
                                width: 4,
                                height: 20,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: EventsPage._brandRed,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const Text(
                                'Filter By',
                                style: TextStyle(
                                  fontSize: 18,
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
                                  width: 4,
                                  height: 20,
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
                                      fontSize: 18,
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
                                const Expanded(child: _InputBox(hint: 'Search', trailing: Icon(Icons.qr_code_scanner, size: 18, color: Color(0xFF9CA3AF)))) ,
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: EventsPage._brandRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Search'),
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
                                  final rows = raw.map<Map<String, dynamic>>((e) {
                                    final m = Map<String, dynamic>.from(e as Map);
                                    return {
                                      'event_id': (m['event_id'] ?? m['id'] ?? '').toString(),
                                      'event_poster_id': (m['event_poster_id'] ?? m['eventPosterID'] ?? '').toString(),
                                      'category_id': (m['category_id'] ?? m['categoryID'] ?? '').toString(),
                                      'event_poster_name': (m['event_poster_name'] ?? '').toString(),
                                      'category_name': (m['category_name'] ?? '').toString(),
                                      'title': (m['title'] ?? '').toString(),
                                      'description': (m['description'] ?? '').toString(),
                                      'location': (m['location'] ?? '').toString(),
                                      'start_time': (m['start_time'] ?? '').toString(),
                                      'end_time': (m['end_time'] ?? '').toString(),
                                      'capacity': (m['capacity'] ?? '').toString(),
                                      'status': (m['status'] ?? '').toString(),
                                      'created_at': (m['created_at'] ?? '').toString(),
                                      'updated_at': (m['updated_at'] ?? '').toString(),
                                    };
                                  }).toList();
                                  return Scrollbar(
                                    thumbVisibility: true,
                                    child: SingleChildScrollView(
                                      primary: true,
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        primary: false,
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(minWidth: 1200),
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
    return ElevatedButton.icon(
      onPressed: () => onPressed(),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        elevation: 0,
      ),
      icon: Icon(Icons.event, color: EventsPage._brandRed, size: 18),
      label: const Text('Add Event'),
    );
  }
}

class _EventsTable extends StatelessWidget {
  const _EventsTable({
    required this.rows,
    required this.onEdit,
    required this.onDelete,
  });
  final List<Map<String, dynamic>> rows;
  final Future<void> Function(Map<String, dynamic> row) onEdit;
  final Future<void> Function(String eventId) onDelete;

  static String _formatDateTime(String iso) {
    if (iso.isEmpty) return '—';
    try {
      final d = DateTime.tryParse(iso);
      if (d == null) return iso;
      return '${d.day} ${_month(d.month)} ${d.year}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }

  static String _month(int m) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return m >= 1 && m <= 12 ? months[m - 1] : '';
  }

  @override
  Widget build(BuildContext context) {
    return Table(
      border: TableBorder.all(color: const Color(0xFFE5E7EB)),
      columnWidths: const {
        0: FixedColumnWidth(80),
        1: FixedColumnWidth(140),
        2: FixedColumnWidth(90),
        3: FixedColumnWidth(90),
        4: FixedColumnWidth(180),
        5: FixedColumnWidth(120),
        6: FixedColumnWidth(120),
        7: FixedColumnWidth(70),
        8: FixedColumnWidth(80),
        9: FixedColumnWidth(120),
        10: FixedColumnWidth(90),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: const [
            _HeaderCell('Event ID'),
            _HeaderCell('Title'),
            _HeaderCell('Poster Name'),
            _HeaderCell('Category Name'),
            _HeaderCell('Location'),
            _HeaderCell('Start Time'),
            _HeaderCell('End Time'),
            _HeaderCell('Capacity'),
            _HeaderCell('Status'),
            _HeaderCell('Created At'),
            _HeaderCell('Actions'),
          ],
        ),
        ...rows.map((r) => TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: [
            _Cell(r['event_id']?.toString() ?? ''),
            _Cell(r['title']?.toString() ?? ''),
            _Cell(r['event_poster_name']?.toString() ?? ''),
            _Cell(r['category_name']?.toString() ?? ''),
            _Cell(r['location']?.toString() ?? ''),
            _Cell(_formatDateTime((r['start_time'] ?? '').toString())),
            _Cell(_formatDateTime((r['end_time'] ?? '').toString())),
            _Cell(r['capacity']?.toString() ?? ''),
            _Cell((r['status'] ?? '').toString()),
            _Cell(_formatDateTime((r['created_at'] ?? '').toString())),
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
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: eventId.isEmpty ? null : onEdit,
            icon: const Icon(Icons.edit, color: Color(0xFFFD4A3A), size: 18),
          ),
          IconButton(
            onPressed: eventId.isEmpty ? null : onDelete,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF374151),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.expand_more, size: 16, color: Color(0xFF9CA3AF)),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}


