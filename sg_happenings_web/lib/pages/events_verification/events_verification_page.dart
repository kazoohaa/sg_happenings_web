import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../components/empty_state.dart';
import '../../core/router/routes.dart';

class EventsVerificationPage extends StatelessWidget {
  const EventsVerificationPage({super.key});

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
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _vScroll = ScrollController();
  final ScrollController _hScroll = ScrollController();

  @override
  void initState() {
    super.initState();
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
    // No data yet: render an empty table (headers only) with the same
    // layout/font/table styling as User Management.
    return Container(
      color: EventsVerificationPage._contentBg,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Text(
                  'Events',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF374151),
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.chevron_right, color: EventsVerificationPage._brandRed, size: 20),
                SizedBox(width: 8),
                Text(
                  'Events Verification',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: EventsVerificationPage._brandRed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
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
                            color: EventsVerificationPage._brandRed,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'List of Pending Events',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () => context.push(Routes.events),
                          icon: const Icon(Icons.history, size: 20),
                          label: const Text('History'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: EventsVerificationPage._brandRed,
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            side: const BorderSide(color: EventsVerificationPage._brandRed, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            textStyle: const TextStyle(
                              fontSize: EventsVerificationPage._uiFontSize,
                              fontWeight: FontWeight.w600,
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
                              style: const TextStyle(fontSize: EventsVerificationPage._uiFontSize),
                              decoration: InputDecoration(
                                hintText: 'Type Search',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: EventsVerificationPage._uiFontSize,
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
                                fontSize: EventsVerificationPage._uiFontSize,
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
                              backgroundColor: EventsVerificationPage._brandRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 34),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                              textStyle: const TextStyle(
                                fontSize: EventsVerificationPage._uiFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: const Text('Search'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ScrollConfiguration(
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
                                  constraints: const BoxConstraints(minWidth: 1700),
                                  child: Table(
                                    border: const TableBorder(
                                      horizontalInside: BorderSide(color: Color(0xFFE5E7EB)),
                                      bottom: BorderSide(color: Color(0xFFE5E7EB)),
                                    ),
                                    columnWidths: const {
                                      0: FixedColumnWidth(180), // Event application ID
                                      1: FixedColumnWidth(160), // Poster ID
                                      2: FixedColumnWidth(160), // Category ID
                                      3: FixedColumnWidth(320), // Title
                                      4: FixedColumnWidth(260), // Location
                                      5: FixedColumnWidth(220), // Start datetime
                                      6: FixedColumnWidth(220), // End datetime
                                      7: FixedColumnWidth(140), // Capacity
                                      8: FixedColumnWidth(160), // Reviewed status
                                      9: FixedColumnWidth(190), // Created on
                                      10: FixedColumnWidth(190), // Reviewed on
                                      11: FixedColumnWidth(180), // Approve/Reject
                                    },
                                    children: const [
                                      TableRow(
                                        decoration: BoxDecoration(color: Color(0xFFF9FAFB)),
                                        children: [
                                          _HeaderCell('Event Application ID'),
                                          _HeaderCell('Event Poster ID'),
                                          _HeaderCell('Category ID'),
                                          _HeaderCell('Title'),
                                          _HeaderCell('Location'),
                                          _HeaderCell('Start DateTime'),
                                          _HeaderCell('End DateTime'),
                                          _HeaderCell('Capacity'),
                                          _HeaderCell('Reviewed Status'),
                                          _HeaderCell('Created On'),
                                          _HeaderCell('Reviewed On'),
                                          _HeaderCell('Approve/Reject'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const EmptyState(
                      title: 'Nothing to see here',
                      subtitle: 'No pending event applications yet.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: EventsVerificationPage._tableFontSize,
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

