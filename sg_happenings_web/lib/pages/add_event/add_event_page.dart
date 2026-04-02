import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../core/datetime_singapore.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

/// Create a new event (admin). Requires at least one user and one category in the API.
class AddEventPage extends StatefulWidget {
  const AddEventPage({
    super.key,
    this.initialEvent,
  });

  /// When provided, the page works in "edit" mode.
  /// Expected keys follow the `/events` list payload (e.g. `event_id`, `title`, etc.).
  final Map<String, dynamic>? initialEvent;

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _capacityController = TextEditingController(text: '50');

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _categories = [];
  bool _lookupsLoading = true;
  String? _lookupError;

  String? _posterId;
  String? _categoryId;
  String _status = 'Published';
  DateTime? _start;
  DateTime? _end;

  static const _statuses = ['Published', 'Cancelled', 'Completed'];

  @override
  void initState() {
    super.initState();
    _loadLookups();
    _hydrateFromInitial(widget.initialEvent);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _loadLookups() async {
    setState(() {
      _lookupsLoading = true;
      _lookupError = null;
    });
    try {
      final usersRes = await ApiService.get('users');
      final catsRes = await ApiService.get('categories');
      if (!mounted) return;
      setState(() {
        _users = List<Map<String, dynamic>>.from(
          (usersRes['users'] as List?) ?? [],
        );
        _categories = List<Map<String, dynamic>>.from(
          (catsRes['categories'] as List?) ?? [],
        );
        _lookupsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _lookupsLoading = false;
        _lookupError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  bool get _isEdit => (widget.initialEvent?['event_id'] ?? '').toString().trim().isNotEmpty;
  String get _eventId => (widget.initialEvent?['event_id'] ?? '').toString().trim();

  void _hydrateFromInitial(Map<String, dynamic>? e) {
    if (e == null) return;

    _titleController.text = (e['title'] ?? '').toString();
    _descriptionController.text = (e['description'] ?? '').toString();
    _locationController.text = (e['location'] ?? '').toString();
    _latController.text = (e['latitude'] ?? '').toString();
    _lngController.text = (e['longitude'] ?? '').toString();
    _capacityController.text = (e['capacity'] ?? '').toString().isEmpty ? '50' : (e['capacity'] ?? '').toString();

    final posterId = (e['event_poster_id'] ?? e['event_posterID'] ?? '').toString();
    final categoryId = (e['category_id'] ?? e['categoryID'] ?? '').toString();
    if (posterId.isNotEmpty) _posterId = posterId;
    if (categoryId.isNotEmpty) _categoryId = categoryId;

    final statusRaw = (e['status'] ?? '').toString().trim();
    if (statusRaw.isNotEmpty) {
      final lower = statusRaw.toLowerCase();
      if (lower == 'published') {
        _status = 'Published';
      } else if (lower == 'cancelled') {
        _status = 'Cancelled';
      } else if (lower == 'completed') {
        _status = 'Completed';
      } else {
        _status = 'Published';
      }
    }

    final startIso = (e['start_time'] ?? '').toString();
    final endIso = (e['end_time'] ?? '').toString();
    final utcS = parseUtcInstant(startIso);
    if (utcS != null) _start = utcToSingaporeWallForPicker(utcS);
    final utcE = parseUtcInstant(endIso);
    if (utcE != null) _end = utcToSingaporeWallForPicker(utcE);
  }

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final base = _start ?? now;
    final lastDate = _end != null
        ? DateTime(_end!.year, _end!.month, _end!.day)
        : DateTime(2100);
    final date = await showDatePicker(
      context: context,
      initialDate: base.isAfter(lastDate) ? lastDate : base,
      firstDate: DateTime(2020),
      lastDate: lastDate,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null || !mounted) return;
    final newStart = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      _start = newStart;
      if (_end != null && !_end!.isAfter(newStart)) {
        _end = null;
      }
    });
  }

  Future<void> _pickEnd() async {
    final now = DateTime.now();
    final DateTime firstDate =
        _start != null ? DateTime(_start!.year, _start!.month, _start!.day) : DateTime(2020);
    var base = _end ?? _start?.add(const Duration(hours: 2)) ?? now.add(const Duration(hours: 2));
    if (base.isBefore(firstDate)) {
      base = firstDate;
    }
    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null || !mounted) return;
    final end = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (_start != null && !end.isAfter(_start!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date and time must be after start'),
          backgroundColor: _brandRed,
        ),
      );
      return;
    }
    setState(() {
      _end = end;
    });
  }

  Future<void> _submit(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    if (_posterId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an event poster'), backgroundColor: _brandRed),
      );
      return;
    }
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a category'), backgroundColor: _brandRed),
      );
      return;
    }
    if (_start == null || _end == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set start and end date/time'), backgroundColor: _brandRed),
      );
      return;
    }
    if (!_end!.isAfter(_start!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End must be after start'), backgroundColor: _brandRed),
      );
      return;
    }

    final cap = int.tryParse(_capacityController.text.trim());
    if (cap == null || cap < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Capacity must be a positive number'), backgroundColor: _brandRed),
      );
      return;
    }

    double? lat;
    double? lng;
    final latStr = _latController.text.trim();
    final lngStr = _lngController.text.trim();
    if (latStr.isNotEmpty) {
      lat = double.tryParse(latStr);
      if (lat == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid latitude'), backgroundColor: _brandRed),
        );
        return;
      }
    }
    if (lngStr.isNotEmpty) {
      lng = double.tryParse(lngStr);
      if (lng == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid longitude'), backgroundColor: _brandRed),
        );
        return;
      }
    }

    final desc = _descriptionController.text.trim();
    final body = <String, dynamic>{
      'event_poster_id': _posterId,
      'category_id': _categoryId,
      'title': _titleController.text.trim(),
      'location': _locationController.text.trim(),
      'start_time': singaporeWallToUtc(_start!).toIso8601String(),
      'end_time': singaporeWallToUtc(_end!).toIso8601String(),
      'capacity': cap,
      'status': _status,
    };
    if (desc.isNotEmpty) {
      body['description'] = desc;
    }
    if (lat != null) {
      body['latitude'] = lat;
    }
    if (lng != null) {
      body['longitude'] = lng;
    }

    try {
      if (_isEdit) {
        await ApiService.put('/events/$_eventId', body);
      } else {
        await ApiService.post('/events', body);
      }
      if (!mounted) return;
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(Routes.events);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: _brandRed,
        ),
      );
    }
  }

  Widget _buildFormCard(BuildContext context) {
    return Container(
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
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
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
                        color: _brandRed,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text(
                      _isEdit ? 'Edit Event' : 'New Event',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: _posterId,
                  decoration: const InputDecoration(
                    labelText: 'Event poster *',
                    border: OutlineInputBorder(),
                  ),
                  items: _users
                      .map(
                        (u) => DropdownMenuItem<String>(
                          value: (u['id'] ?? '').toString(),
                          child: Text(
                            '${u['name'] ?? u['id']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .where((item) => item.value!.isNotEmpty)
                      .toList(),
                  onChanged: (v) => setState(() => _posterId = v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (c) => DropdownMenuItem<String>(
                          value: (c['id'] ?? '').toString(),
                          child: Text(
                            '${c['name'] ?? c['id']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .where((item) => item.value!.isNotEmpty)
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        decoration: const InputDecoration(
                          labelText: 'Latitude (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lngController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        decoration: const InputDecoration(
                          labelText: 'Longitude (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickStart,
                        icon: const Icon(Icons.schedule, size: 18),
                        label: Text('Start: ${formatSingaporeWallLabel(_start)}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickEnd,
                        icon: const Icon(Icons.schedule, size: 18),
                        label: Text('End: ${formatSingaporeWallLabel(_end)}'),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Start and end times are in Singapore (SGT).',
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _capacityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Capacity *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          final n = int.tryParse(v.trim());
                          if (n == null || n < 1) return 'Must be ≥ 1';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: _statuses
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(Routes.events);
                        }
                      },
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => _submit(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brandRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(_isEdit ? 'Save changes' : 'Create event'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_lookupsLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFFD4A3A)));
    }
    if (_lookupError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_lookupError!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _loadLookups, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_users.isEmpty || _categories.isEmpty) {
      return Center(
        child: Text(
          _users.isEmpty && _categories.isEmpty
              ? 'Add at least one user and one category before creating events.'
              : _users.isEmpty
                  ? 'Add at least one user (event poster) first.'
                  : 'Add at least one category first.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return Builder(builder: (context) => _buildFormCard(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          const AppSidebar(currentPage: Routes.events),
          const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppTopBar(),
                Expanded(
                  child: Container(
                    color: _contentBg,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            _isEdit ? 'Edit Event' : 'Add Event',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(child: _buildMainContent()),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
