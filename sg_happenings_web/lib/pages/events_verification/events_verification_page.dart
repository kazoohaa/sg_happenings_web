import 'package:flutter/material.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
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
                        const Expanded(
                          child: Text(
                            'List of Pending Events',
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
                    Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 1250),
                            child: Table(
                              border: const TableBorder(
                                horizontalInside: BorderSide(color: Color(0xFFE5E7EB)),
                                bottom: BorderSide(color: Color(0xFFE5E7EB)),
                              ),
                              columnWidths: const {
                                0: FixedColumnWidth(140),
                                1: FixedColumnWidth(320),
                                2: FixedColumnWidth(220),
                                3: FixedColumnWidth(220),
                                4: FixedColumnWidth(260),
                                5: FixedColumnWidth(220),
                                6: FixedColumnWidth(220),
                                7: FixedColumnWidth(160),
                              },
                              children: const [
                                TableRow(
                                  decoration: BoxDecoration(color: Color(0xFFF9FAFB)),
                                  children: [
                                    _HeaderCell('Event ID'),
                                    _HeaderCell('Title'),
                                    _HeaderCell('Poster Name'),
                                    _HeaderCell('Category Name'),
                                    _HeaderCell('Location'),
                                    _HeaderCell('Start Time'),
                                    _HeaderCell('End Time'),
                                    _HeaderCell('Approve/Reject'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text(
                        'No pending events yet.',
                        style: TextStyle(fontSize: EventsVerificationPage._uiFontSize, color: Color(0xFF6B7280)),
                      ),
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

