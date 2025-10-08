import 'package:flutter/material.dart';
import '../../components/app_sidebar.dart';
import '../event_poster_history/event_poster_history.dart';

class EventPosterManagementPage extends StatelessWidget {
  const EventPosterManagementPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _topBar = Color(0xFFF8F1E6);
  static const Color _contentBg = Color(0xFFF3F6FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          AppSidebar(currentPage: 'event_poster_management'),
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
          color: EventPosterManagementPage._topBar,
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
            color: EventPosterManagementPage._contentBg,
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
                        color: EventPosterManagementPage._brandRed,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Verify Event Posters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: EventPosterManagementPage._brandRed,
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
                                  color: EventPosterManagementPage._brandRed,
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
                                  backgroundColor: EventPosterManagementPage._brandRed,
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
                  // List of Pending Event Posters Section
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
                                    color: EventPosterManagementPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Text(
                                  'List of Pending Event Posters',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Search bar and History button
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
                                            Icons.search,
                                            color: Color(0xFF9CA3AF),
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const EventPosterHistoryPage(),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF374151),
                                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text('History'),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: EventPosterManagementPage._brandRed,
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
                            // Event Poster table
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    _EventPosterTable(),
                                  ],
                                ),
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

class _EventPosterTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> eventPosters = [
      {
        'id': 'ID-06',
        'name': 'Suntec',
        'email': 'suntec@suntec.com',
        'organization': 'Suntec Singapore',
        'createdOn': '13 July',
      },
      {
        'id': 'ID-09',
        'name': 'Takashimaya',
        'email': 'taka@gmail.com',
        'organization': 'Takashimaya',
        'createdOn': '13 July',
      },
      {
        'id': 'ID-14',
        'name': 'Rachel',
        'email': 'rachel@outlook.com',
        'organization': 'Small Business',
        'createdOn': '13 July',
      },
      {
        'id': 'ID-25',
        'name': 'Tiffany Wong',
        'email': 'Tif@email.com',
        'organization': 'Ticketmaster',
        'createdOn': '13 July',
      },
      {
        'id': 'ID-26',
        'name': 'Raj',
        'email': 'heyme@outlook.com',
        'organization': 'Mcdonalds',
        'createdOn': '15 July',
      },
    ];

    return Table(
      border: TableBorder.all(color: const Color(0xFFE5E7EB)),
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(2.5),
        3: FlexColumnWidth(2),
        4: FlexColumnWidth(1.5),
        5: FlexColumnWidth(1),
        6: FlexColumnWidth(1.5),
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
            _TableHeaderCell('Approve/Reject'),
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
  final bool isActions;
  
  const _TableCell(
    this.text, {
    this.isLink = false,
    this.isActions = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isActions) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {
                // Approve action
                _showActionDialog(context, 'Approve', 'Are you sure you want to approve this event poster?');
              },
              icon: const Icon(
                Icons.check,
                color: Color(0xFF10B981),
                size: 20,
              ),
            ),
            IconButton(
              onPressed: () {
                // Reject action
                _showActionDialog(context, 'Reject', 'Are you sure you want to reject this event poster?');
              },
              icon: const Icon(
                Icons.close,
                color: Color(0xFFEF4444),
                size: 20,
              ),
            ),
          ],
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
              child: Text(
                text,
                style: const TextStyle(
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

  void _showActionDialog(BuildContext context, String action, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('$action Event Poster'),
          content: Text(message),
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
                // Handle the action here
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Event poster $action successfully'),
                    backgroundColor: action == 'Approve' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: action == 'Approve' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                foregroundColor: Colors.white,
              ),
              child: Text(action),
            ),
          ],
        );
      },
    );
  }
}
