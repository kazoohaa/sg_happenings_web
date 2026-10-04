import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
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
  /// Thumbnail card (matches design references).
  static const Color _thumbSurface = Color(0xFFF2F4F7);
  static const Color _thumbIcon = Color(0xFF98A2B3);
  static const Color _thumbRemove = Color(0xFF475467);
  static const Color _galleryBorder = Color(0xFFBFDBFE);

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _capacityController = TextEditingController(text: '50');

  /// Public URLs for `event_media` (from upload API or legacy pasted URLs).
  List<TextEditingController> _mediaUrlControllers = [];

  /// Slot index currently uploading a file to the API.
  int? _uploadingMediaIndex;

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _categories = [];
  bool _lookupsLoading = true;
  String? _lookupError;

  String? _posterId;
  final List<String> _selectedCategoryIds = [];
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
    _postalCodeController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _capacityController.dispose();
    for (final c in _mediaUrlControllers) {
      c.dispose();
    }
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
    _postalCodeController.text = (e['postal_code'] ?? '').toString();
    _latController.text = (e['latitude'] ?? '').toString();
    _lngController.text = (e['longitude'] ?? '').toString();
    _capacityController.text = (e['capacity'] ?? '').toString().isEmpty ? '50' : (e['capacity'] ?? '').toString();

    final posterId = (e['event_poster_id'] ?? e['event_posterID'] ?? '').toString();
    if (posterId.isNotEmpty) _posterId = posterId;

    _selectedCategoryIds.clear();
    final rawIds = e['category_ids'];
    if (rawIds is List) {
      for (final x in rawIds) {
        final s = x.toString().trim();
        if (s.isNotEmpty && !_selectedCategoryIds.contains(s)) {
          _selectedCategoryIds.add(s);
        }
      }
    }
    if (_selectedCategoryIds.isEmpty) {
      final categoryId = (e['category_id'] ?? e['categoryID'] ?? '').toString().trim();
      if (categoryId.isNotEmpty) _selectedCategoryIds.add(categoryId);
    }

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

    _hydrateMediaUrls(e['media_urls']);
  }

  void _hydrateMediaUrls(dynamic raw) {
    for (final c in _mediaUrlControllers) {
      c.dispose();
    }
    _mediaUrlControllers = [];
    if (raw is List) {
      for (final x in raw) {
        final s = x.toString().trim();
        if (s.isNotEmpty) {
          _mediaUrlControllers.add(TextEditingController(text: s));
        }
      }
    }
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
    if (_selectedCategoryIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one category'), backgroundColor: _brandRed),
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
    final postal = _postalCodeController.text.trim();
    final body = <String, dynamic>{
      'event_poster_id': _posterId,
      'category_ids': List<String>.from(_selectedCategoryIds),
      'title': _titleController.text.trim(),
      'location': _locationController.text.trim(),
      'postal_code': postal,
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
    body['media_urls'] =
        _mediaUrlControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();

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

  bool _uploadBusy() => _uploadingMediaIndex != null;

  bool _isLikelyVideoUrl(String url) {
    final path = url.split('?').first.toLowerCase();
    return path.endsWith('.mp4') || path.endsWith('.webm') || path.endsWith('.mov');
  }

  void _discardAppendedEmptySlotIfNeeded(bool appendedNewSlot, int index) {
    if (!appendedNewSlot) return;
    if (index < 0 || index >= _mediaUrlControllers.length) return;
    if (_mediaUrlControllers[index].text.trim().isNotEmpty) return;
    _mediaUrlControllers[index].dispose();
    _mediaUrlControllers.removeAt(index);
  }

  Future<void> _pickAndUpload({int? existingSlotIndex}) async {
    final appendedNewSlot = existingSlotIndex == null;
    final int index;
    if (existingSlotIndex != null) {
      index = existingSlotIndex;
    } else {
      setState(() => _mediaUrlControllers.add(TextEditingController()));
      index = _mediaUrlControllers.length - 1;
    }

    setState(() => _uploadingMediaIndex = index);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'mp4', 'webm', 'mov'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        if (!mounted) return;
        setState(() {
          _uploadingMediaIndex = null;
          _discardAppendedEmptySlotIfNeeded(appendedNewSlot, index);
        });
        return;
      }
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        if (!mounted) return;
        setState(() {
          _uploadingMediaIndex = null;
          _discardAppendedEmptySlotIfNeeded(appendedNewSlot, index);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not read file (try a smaller file)'),
              backgroundColor: _brandRed,
            ),
          );
        }
        return;
      }
      final res = await ApiService.uploadEventMedia(bytes, file.name);
      final url = (res['url'] ?? '').toString();
      if (url.isEmpty) {
        throw Exception('Upload did not return a URL');
      }
      if (!mounted) return;
      setState(() {
        _mediaUrlControllers[index].text = url;
        _uploadingMediaIndex = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _uploadingMediaIndex = null;
        _discardAppendedEmptySlotIfNeeded(appendedNewSlot, index);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: _brandRed,
        ),
      );
    }
  }

  void _removeMediaSlot(int i) {
    setState(() {
      _mediaUrlControllers[i].dispose();
      _mediaUrlControllers.removeAt(i);
    });
  }

  void _openImageFullscreen(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) {
        final topPad = MediaQuery.paddingOf(ctx).top;
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    webHtmlElementStrategy:
                        kIsWeb ? WebHtmlElementStrategy.prefer : WebHtmlElementStrategy.never,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        width: 120,
                        height: 120,
                        child: Center(child: CircularProgressIndicator(color: Colors.white)),
                      );
                    },
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(32),
                      child: Icon(Icons.image_outlined, color: Colors.white54, size: 64),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topPad + 8,
                right: 8,
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openVideoDialog(BuildContext context, String videoUrl) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) => _EventVideoDialog(url: videoUrl),
    );
  }

  Widget _thumbIdleSurface() {
    return const ColoredBox(
      color: _thumbSurface,
      child: Center(
        child: Icon(Icons.image_outlined, size: 38, color: _thumbIcon),
      ),
    );
  }

  Widget _buildGalleryNetworkImage(String url, double thumb, BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSide = (thumb * dpr).round().clamp(1, 2048);
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: thumb,
      height: thumb,
      gaplessPlayback: true,
      cacheWidth: cacheSide,
      cacheHeight: cacheSide,
      webHtmlElementStrategy:
          kIsWeb ? WebHtmlElementStrategy.prefer : WebHtmlElementStrategy.never,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _thumbIdleSurface();
      },
      errorBuilder: (_, __, ___) => _thumbIdleSurface(),
    );
  }

  Widget _buildGalleryThumb(
    BuildContext context,
    int i,
    String url,
    bool uploading,
    bool globalBusy,
  ) {
    final video = url.isNotEmpty && _isLikelyVideoUrl(url);
    const thumb = 104.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          elevation: 0,
          shadowColor: Colors.transparent,
          child: InkWell(
            onTap: uploading || url.isEmpty
                ? null
                : () {
                    if (video) {
                      _openVideoDialog(context, url);
                    } else {
                      _openImageFullscreen(context, url);
                    }
                  },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: thumb,
              height: thumb,
              decoration: BoxDecoration(
                color: _thumbSurface,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: uploading
                  ? const ColoredBox(
                      color: _thumbSurface,
                      child: Center(
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            color: _brandRed,
                            strokeWidth: 2.2,
                          ),
                        ),
                      ),
                    )
                  : video
                      ? const ColoredBox(
                          color: _thumbSurface,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.videocam_outlined, size: 34, color: _thumbIcon),
                              SizedBox(height: 4),
                              Text(
                                'Video',
                                style: TextStyle(fontSize: 11, color: _thumbIcon, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        )
                      : _buildGalleryNetworkImage(url, thumb, context),
            ),
          ),
        ),
        Positioned(
          top: -5,
          right: -5,
          child: Material(
            color: _thumbRemove,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            shadowColor: Colors.black26,
            child: InkWell(
              onTap: globalBusy ? null : () => _removeMediaSlot(i),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 26,
                height: 26,
                child: Icon(Icons.close, size: 15, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGalleryInner(BuildContext context) {
    final globalBusy = _uploadBusy();
    final tiles = <Widget>[];
    for (var i = 0; i < _mediaUrlControllers.length; i++) {
      final url = _mediaUrlControllers[i].text.trim();
      final uploading = _uploadingMediaIndex == i;
      if (url.isEmpty && !uploading) continue;
      tiles.add(_buildGalleryThumb(context, i, url, uploading, globalBusy));
    }

    if (tiles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_library_outlined, size: 48, color: Color(0xFF93C5FD)),
              SizedBox(height: 12),
              Text(
                'No files yet',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF6B7280)),
              ),
              SizedBox(height: 4),
              Text(
                'Use the button below to add images or videos',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
              ),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: tiles,
    );
  }

  Widget _buildEventMediaSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Event media (optional)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Upload images or videos. Tap an image to view full size. Use ✕ on a thumbnail to remove it before saving.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 168),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _galleryBorder, width: 1.5),
          ),
          child: _buildGalleryInner(context),
        ),
        const SizedBox(height: 20),
        const Text(
          'Upload Image / Video',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _uploadBusy() ? null : () => _pickAndUpload(),
          icon: const Icon(Icons.upload_rounded, size: 20, color: _brandRed),
          label: const Text('Upload Image / Video'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF111827),
            side: const BorderSide(color: _brandRed),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
      ],
    );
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
                  initialValue: _posterId,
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
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Categories *',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((c) {
                    final id = (c['id'] ?? '').toString();
                    if (id.isEmpty) return const SizedBox.shrink();
                    final name = '${c['name'] ?? c['id']}';
                    final selected = _selectedCategoryIds.contains(id);
                    return FilterChip(
                      label: Text(name, overflow: TextOverflow.ellipsis),
                      selected: selected,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            if (!_selectedCategoryIds.contains(id)) {
                              _selectedCategoryIds.add(id);
                            }
                          } else {
                            _selectedCategoryIds.remove(id);
                          }
                        });
                      },
                      selectedColor: _brandRed.withValues(alpha: 0.18),
                      checkmarkColor: _brandRed,
                      labelStyle: TextStyle(
                        color: selected ? const Color(0xFF111827) : const Color(0xFF6B7280),
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                      side: BorderSide(
                        color: selected ? _brandRed : const Color(0xFFE5E7EB),
                      ),
                    );
                  }).toList(),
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
                TextFormField(
                  controller: _postalCodeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Postal Code *',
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
                        initialValue: _status,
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
                const SizedBox(height: 24),
                _buildEventMediaSection(context),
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

/// Full-screen video preview for uploaded event media (network URL).
class _EventVideoDialog extends StatefulWidget {
  const _EventVideoDialog({required this.url});

  final String url;

  @override
  State<_EventVideoDialog> createState() => _EventVideoDialogState();
}

class _EventVideoDialogState extends State<_EventVideoDialog> {
  VideoPlayerController? _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      c.addListener(() {
        if (mounted) setState(() {});
      });
      setState(() {
        _controller = c;
        _loading = false;
      });
    } catch (_) {
      await c.dispose();
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: _loading
                ? const CircularProgressIndicator(color: Colors.white)
                : _failed || _controller == null
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Could not play this video in the browser. The file is still saved if upload succeeded.',
                          style: TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: VideoPlayer(_controller!),
                      ),
          ),
          if (!_loading && !_failed && _controller != null)
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    iconSize: 36,
                    onPressed: () {
                      setState(() {
                        if (_controller!.value.isPlaying) {
                          _controller!.pause();
                        } else {
                          _controller!.play();
                        }
                      });
                    },
                    icon: Icon(_controller!.value.isPlaying ? Icons.pause : Icons.play_arrow),
                  ),
                ],
              ),
            ),
          Positioned(
            top: topPad + 8,
            right: 8,
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}
