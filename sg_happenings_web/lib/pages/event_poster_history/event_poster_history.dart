import 'package:flutter/material.dart';
import '../../components/app_sidebar.dart';
import '../../core/router/routes.dart';

class EventPosterHistoryPage extends StatelessWidget {
  const EventPosterHistoryPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _topBar = Color(0xFFF8F1E6);
  static const Color _contentBg = Color(0xFFF3F6FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          AppSidebar(currentPage: Routes.eventPosterManagement),
          VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          Expanded(child: _MainArea()),
        ],
      ),
    );
  }
}

class _MainArea extends StatelessWidget {
  const _MainArea();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 64,
          color: EventPosterHistoryPage._topBar,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Image.asset(
                'assets/SG_Happenings_Logo_Vertical.png',
                height: 32,
                filterQuality: FilterQuality.medium,
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: EventPosterHistoryPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Breadcrumb
                  Row(
                    children: [
                      const Text(
                        'User Management',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right,
                        color: EventPosterHistoryPage._brandRed,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Verify Event Posters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: EventPosterHistoryPage._brandRed,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right,
                        color: EventPosterHistoryPage._brandRed,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'History',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: EventPosterHistoryPage._brandRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Filter By Section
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
                          // Section title with red bar
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 20,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: EventPosterHistoryPage._brandRed,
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
                          const SizedBox(height: 20),
                          // Filter inputs
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Start Date',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF374151),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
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
                                                hintText: 'Select start date',
                                                border: InputBorder.none,
                                                hintStyle: TextStyle(
                                                  color: Color(0xFF9CA3AF),
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {},
                                            icon: const Icon(
                                              Icons.calendar_today,
                                              color: Color(0xFF9CA3AF),
                                              size: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'End Date',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF374151),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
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
                                                hintText: 'Select end date',
                                                border: InputBorder.none,
                                                hintStyle: TextStyle(
                                                  color: Color(0xFF9CA3AF),
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {},
                                            icon: const Icon(
                                              Icons.calendar_today,
                                              color: Color(0xFF9CA3AF),
                                              size: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: EventPosterHistoryPage._brandRed,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text('Search'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // History of Event Posters Section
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
                            // Section title with red bar
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 20,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: EventPosterHistoryPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Text(
                                  'History of Event Posters',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Search bar
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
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
                                              hintText: 'Search',
                                              border: InputBorder.none,
                                              hintStyle: TextStyle(
                                                color: Color(0xFF9CA3AF),
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {},
                                          icon: const Icon(
                                            Icons.clear,
                                            color: Color(0xFF9CA3AF),
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: EventPosterHistoryPage._brandRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text('Search'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Event Poster history table
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return Scrollbar(
                                    thumbVisibility: true,
                                    trackVisibility: true,
                                    thickness: 8.0,
                                    radius: const Radius.circular(4.0),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.vertical,
                                      child: Scrollbar(
                                        thumbVisibility: true,
                                        trackVisibility: true,
                                        thickness: 8.0,
                                        radius: const Radius.circular(4.0),
                                        scrollbarOrientation: ScrollbarOrientation.bottom,
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          physics: const BouncingScrollPhysics(),
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              minWidth: 1800, // Fixed minimum width to ensure horizontal scrolling
                                            ),
                                            child: _EventPosterHistoryTable(),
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
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> eventPosters = [
      {
        'id': 'ID-06',
        'name': 'Suntec',
        'email': 'suntec@suntec.com',
        'organization': 'Suntec Singapore',
        'createdOn': '07 July',
        'status': 'Approved',
        'statusColor': const Color(0xFF10B981),
        'dateApprovedRejected': '11 July',
        'approver': 'Jason Castro',
      },
      {
        'id': 'ID-09',
        'name': 'Takashimaya',
        'email': 'taka@gmail.com',
        'organization': 'Takashimaya',
        'createdOn': '06 July',
        'status': 'Approved',
        'statusColor': const Color(0xFF10B981),
        'dateApprovedRejected': '11 July',
        'approver': 'Jason Castro',
      },
      {
        'id': 'ID-14',
        'name': 'Rachel',
        'email': 'rachel@outlook.com',
        'organization': 'Small Business',
        'createdOn': '05 July',
        'status': 'Rejected',
        'statusColor': const Color(0xFFEF4444),
        'dateApprovedRejected': '8 July',
        'approver': 'Jason Castro',
      },
      {
        'id': 'ID-25',
        'name': 'Tiffany Wong',
        'email': 'Tif@email.com',
        'organization': 'Ticketmaster',
        'createdOn': '13 June',
        'status': 'Rejected',
        'statusColor': const Color(0xFFEF4444),
        'dateApprovedRejected': '16 June',
        'approver': 'Melody',
      },
      {
        'id': 'ID-26',
        'name': 'Raj',
        'email': 'heyme@outlook.com',
        'organization': 'Mcdonalds',
        'createdOn': '16 May',
        'status': 'Approved',
        'statusColor': const Color(0xFF10B981),
        'dateApprovedRejected': '20 May',
        'approver': 'Melody',
      },
    ];

    return Table(
      border: TableBorder.all(color: const Color(0xFFE5E7EB)),
      columnWidths: const {
        0: FixedColumnWidth(80),
        1: FixedColumnWidth(120),
        2: FixedColumnWidth(200),
        3: FixedColumnWidth(150),
        4: FixedColumnWidth(100),
        5: FixedColumnWidth(80),
        6: FixedColumnWidth(120),
        7: FixedColumnWidth(150),
        8: FixedColumnWidth(120),
        9: FixedColumnWidth(80),
      },
      children: [
        // Table header
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: [
            _TableHeaderCell('User ID'),
            _TableHeaderCell('Name'),
            _TableHeaderCell('Email'),
            _TableHeaderCell('Organization'),
            _TableHeaderCell('Created On'),
            _TableHeaderCell('Details'),
            _TableHeaderCell('Approved/Rejected'),
            _TableHeaderCell('Date Approved/Rejected'),
            _TableHeaderCell('Approver'),
            _TableHeaderCell('Actions'),
          ],
        ),
        // Table rows
        ...eventPosters.map((poster) => TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: [
            _TableCell(poster['id']),
            _TableCell(poster['name']),
            _TableCell(
              poster['email'],
              isLink: true,
            ),
            _TableCell(poster['organization']),
            _TableCell(poster['createdOn']),
            _TableCell(
              'Links',
              isLink: true,
            ),
            _TableCell('', isStatus: true, status: poster['status'], statusColor: poster['statusColor']),
            _TableCell(poster['dateApprovedRejected']),
            _TableCell(poster['approver']),
            _TableCell('', isActions: true),
          ],
        )),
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
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.expand_more,
            size: 16,
            color: Color(0xFF9CA3AF),
          ),
        ],
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isLink;
  final bool isStatus;
  final bool isActions;
  final String? status;
  final Color? statusColor;
  
  const _TableCell(
    this.text, {
    this.isLink = false,
    this.isStatus = false,
    this.isActions = false,
    this.status,
    this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isStatus) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              status ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    if (isActions) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Center(
          child: IconButton(
            onPressed: () {
              // Handle edit action
              _showEditDialog(context);
            },
            icon: const Icon(
              Icons.edit,
              color: EventPosterHistoryPage._brandRed,
              size: 18,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: isLink
          ? GestureDetector(
              onTap: () {
                // Handle link tap
              },
              child: const Text(
                'Links',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                ),
              ),
            )
          : Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF374151),
              ),
            ),
    );
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Event Poster'),
          content: const Text('Edit functionality will be implemented here.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Edit functionality coming soon'),
                    backgroundColor: EventPosterHistoryPage._brandRed,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: EventPosterHistoryPage._brandRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
