import 'package:flutter/material.dart';
import '../../components/app_sidebar.dart';
import '../add_user/add_user_page.dart';

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _topBar = Color(0xFFF8F1E6);
  static const Color _contentBg = Color(0xFFF3F6FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          AppSidebar(currentPage: 'user_management'),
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
          color: UserManagementPage._topBar,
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
            color: UserManagementPage._contentBg,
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
                        color: UserManagementPage._brandRed,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Manage Users',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: UserManagementPage._brandRed,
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
                            // Section title with red bar
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 20,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: UserManagementPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Text(
                                  'List of Users',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Search bar and Add User button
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
                                    backgroundColor: UserManagementPage._brandRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text('Search'),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const AddUserPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.person_add, size: 16),
                                  label: const Text('Add User'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: UserManagementPage._brandRed,
                                    side: const BorderSide(color: UserManagementPage._brandRed),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // User table
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    _UserTable(),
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

class _UserTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> users = [
      {
        'id': 'ID-01',
        'name': 'Jason Castro',
        'email': 'Jason@gmail.com',
        'role': 'Admin',
        'createdOn': '13 July',
        'status': 'Active',
        'statusColor': const Color(0xFF10B981),
      },
      {
        'id': 'ID-02',
        'name': 'John Cena',
        'email': 'Cenaaaa@gmail.com',
        'role': 'Event Poster',
        'createdOn': '13 July',
        'status': 'Active',
        'statusColor': const Color(0xFF10B981),
      },
      {
        'id': 'ID-03',
        'name': 'Selena',
        'email': 'Kyle123@outlook.com',
        'role': 'User',
        'createdOn': '13 July',
        'status': 'Active',
        'statusColor': const Color(0xFF10B981),
      },
      {
        'id': 'ID-04',
        'name': 'Tiffany Wong',
        'email': 'Tif@email.com',
        'role': 'User',
        'createdOn': '13 July',
        'status': 'Suspended',
        'statusColor': const Color(0xFF6B7280),
      },
      {
        'id': 'ID-05',
        'name': 'Raj',
        'email': 'heyitsraj@outlook.com',
        'role': 'User',
        'createdOn': '15 July',
        'status': 'Active',
        'statusColor': const Color(0xFF10B981),
      },
    ];

    return Table(
      border: TableBorder.all(color: const Color(0xFFE5E7EB)),
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(2.5),
        3: FlexColumnWidth(1.5),
        4: FlexColumnWidth(1.5),
        5: FlexColumnWidth(1),
        6: FlexColumnWidth(1),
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
            _TableHeaderCell('User Role'),
            _TableHeaderCell('Created On'),
            _TableHeaderCell('Status'),
            _TableHeaderCell('Actions'),
          ],
        ),
        // Table rows
        ...users.map((user) => TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: [
            _TableCell(user['id']),
            _TableCell(user['name']),
            _TableCell(
              user['email'],
              isLink: true,
            ),
            _TableCell(user['role']),
            _TableCell(user['createdOn']),
            _TableCell(
              user['status'],
              textColor: user['statusColor'],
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
  final Color? textColor;
  
  const _TableCell(
    this.text, {
    this.isLink = false,
    this.isActions = false,
    this.textColor,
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
              onPressed: () {},
              icon: const Icon(
                Icons.edit,
                color: UserManagementPage._brandRed,
                size: 18,
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.delete,
                color: UserManagementPage._brandRed,
                size: 18,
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
              onTap: () {},
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                ),
              ),
            )
          : Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: textColor ?? const Color(0xFF374151),
              ),
            ),
    );
  }
}

