import 'package:flutter/material.dart';
import '../../components/app_sidebar.dart';
import '../send_notifications/send_notifications_page.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _topBar = Color(0xFFF8F1E6);
  static const Color _contentBg = Color(0xFFF3F6FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          AppSidebar(currentPage: 'notifications'),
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
          color: NotificationsPage._topBar,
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
            color: NotificationsPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Filter By card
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
                                  color: NotificationsPage._brandRed,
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
                            children: const [
                              Expanded(child: _InputBox(hint: 'Start Date', trailing: Icon(Icons.calendar_today, size: 16, color: Color(0xFF9CA3AF)))),
                              SizedBox(width: 12),
                              Expanded(child: _InputBox(hint: 'End Date', trailing: Icon(Icons.calendar_today, size: 16, color: Color(0xFF9CA3AF)))),
                              SizedBox(width: 12),
                              Expanded(child: _InputBox(hint: 'Category', trailing: Icon(Icons.expand_more, size: 16, color: Color(0xFF9CA3AF)))),
                              SizedBox(width: 12),
                              _SearchButton(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // List of Notifications card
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
                              children: const [
                                _SectionTitle('List of Notifications'),
                                Spacer(),
                                _SendNotificationButton(),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: const [
                                Expanded(child: _InputBox(hint: 'Search', trailing: Icon(Icons.qr_code_scanner, size: 18, color: Color(0xFF9CA3AF)))),
                                SizedBox(width: 12),
                                _SearchButton(),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: Scrollbar(
                                thumbVisibility: true,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.vertical,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(minWidth: 1150),
                                      child: _NotificationsTable(),
                                    ),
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
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: NotificationsPage._brandRed,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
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
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
              ),
            ),
          ),
          if (trailing != null) Padding(padding: const EdgeInsets.only(right: 8), child: trailing!),
        ],
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton();
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: NotificationsPage._brandRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: const Text('Search'),
    );
  }
}

class _SendNotificationButton extends StatelessWidget {
  const _SendNotificationButton();
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const SendNotificationsPage(),
          ),
        );
      },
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
      icon: Icon(Icons.send, color: NotificationsPage._brandRed, size: 18),
      label: const Text('Send Notification'),
    );
  }
}

class _NotificationsTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> rows = [
      {'id': 'ID-01', 'title': 'Promotions', 'desc': 'Test test test', 'type': 'Update', 'by': 'Jason Castro', 'on': '13 July'},
      {'id': 'ID-02', 'title': 'Takashimaya', 'desc': 'Test test test', 'type': 'Cultural', 'by': 'Jason Castro', 'on': '13 July'},
      {'id': 'ID-03', 'title': 'Rachel', 'desc': 'Test test test', 'type': 'Sports', 'by': 'Jason Castro', 'on': '13 July'},
      {'id': 'ID-04', 'title': 'Tiffany Wong', 'desc': 'Test test test', 'type': 'Pop-up', 'by': 'Jason Castro', 'on': '13 July'},
      {'id': 'ID-05', 'title': 'Raj', 'desc': 'Test test test', 'type': 'Performances', 'by': 'Jason Castro', 'on': '15 July'},
    ];

    return Table(
      border: TableBorder.all(color: const Color(0xFFE5E7EB)),
      columnWidths: const {
        0: FixedColumnWidth(120),
        1: FixedColumnWidth(200),
        2: FixedColumnWidth(280),
        3: FixedColumnWidth(160),
        4: FixedColumnWidth(150),
        5: FixedColumnWidth(120),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: const [
            _HeaderCell('Notification ID'),
            _HeaderCell('Title'),
            _HeaderCell('Description'),
            _HeaderCell('Notification Type'),
            _HeaderCell('Created By'),
            _HeaderCell('Created On'),
          ],
        ),
        ...rows.map((r) => TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          children: [
            _Cell(r['id'] ?? ''),
            _Cell(r['title'] ?? ''),
            _Cell(r['desc'] ?? ''),
            _Cell(r['type'] ?? ''),
            _Cell(r['by'] ?? ''),
            _Cell(r['on'] ?? ''),
          ],
        )),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text);
  final String text;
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
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}


