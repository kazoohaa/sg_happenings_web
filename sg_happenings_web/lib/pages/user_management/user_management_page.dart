import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../components/empty_state.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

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
                AppSidebar(currentPage: Routes.userManagement),
                VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                Expanded(child: _UserListMainArea()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _UserListMainArea extends StatefulWidget {
  const _UserListMainArea();

  @override
  State<_UserListMainArea> createState() => _UserListMainAreaState();
}

class _UserListMainAreaState extends State<_UserListMainArea> {
  late Future<Map<String, dynamic>> _usersFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _usersFuture = ApiService.get('users');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadUsers() {
    setState(() {
      _usersFuture = ApiService.get('users');
    });
  }

  Future<void> _confirmAndDeleteUser(
    BuildContext context,
    String userId,
    String displayName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete user?'),
        content: Text(
          displayName.isNotEmpty
              ? 'Remove $displayName ($userId)? This cannot be undone.'
              : 'Remove user $userId? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: UserManagementPage._brandRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ApiService.delete('/users/${Uri.encodeComponent(userId)}');
      if (!mounted) return;
      _reloadUsers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: UserManagementPage._brandRed,
        ),
      );
    }
  }

  Future<void> _onEditUser(BuildContext context, Map<String, dynamic> user) async {
    final saved = await context.push<bool>(Routes.addUser, extra: user);
    if (!mounted) return;
    if (saved == true) {
      _reloadUsers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User updated')),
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
                          fontSize: 30,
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
                          fontSize: 26,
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
                            // Section title with red bar + Add User button
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 25,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: UserManagementPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'List of Users',
                                    style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final created = await context.push<bool>(Routes.addUser);
                                    if (!mounted) return;
                                    _reloadUsers();
                                    if (created == true) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('User created')),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.person_add, size: 22),
                                  label: const Text('Add User'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: UserManagementPage._brandRed,
                                    backgroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
                                    side: const BorderSide(color: UserManagementPage._brandRed, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: UserManagementPage._uiFontSize,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Search bar
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 52,
                                    child: TextField(
                                      controller: _searchController,
                                      style: const TextStyle(fontSize: UserManagementPage._uiFontSize),
                                      decoration: InputDecoration(
                                        hintText: 'Type Search',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: UserManagementPage._uiFontSize,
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
                                        fontSize: UserManagementPage._uiFontSize,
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
                                      backgroundColor: UserManagementPage._brandRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 34),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                      textStyle: const TextStyle(
                                        fontSize: UserManagementPage._uiFontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    child: const Text('Search'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // User table
                            Expanded(
                              child: FutureBuilder<Map<String, dynamic>>(
                                future: _usersFuture,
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
                                            'Failed to load users',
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
                                  final raw = (data['users'] as List?) ?? [];
                                  if (raw.isEmpty) {
                                    return const EmptyState(
                                      title: 'Nothing to see here',
                                      subtitle: 'No users found yet.',
                                    );
                                  }
                                  final users = raw.map<Map<String, dynamic>>((e) {
                                    final m = Map<String, dynamic>.from(e as Map);
                                    final status = (m['status'] ?? 'Active').toString();
                                    return {
                                      'id': (m['id'] ?? '').toString(),
                                      'username': (m['username'] ?? '').toString(),
                                      'employeeId': (m['employee_id'] ?? m['id'] ?? '').toString(),
                                      'name': (m['name'] ?? '').toString(),
                                      'alias': (m['alias'] ?? '').toString(),
                                      'email': (m['email'] ?? '').toString(),
                                      'role': (m['role'] ?? '').toString(),
                                      'createdOn': (m['created_on'] ?? '').toString(),
                                      'status': status,
                                      'statusColor': status == 'Active' ? const Color(0xFF10B981) : const Color(0xFF6B7280),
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
                                          // Make the table wider than the viewport so horizontal
                                          // scrolling feels natural when there are many columns.
                                          constraints: const BoxConstraints(minWidth: 1150),
                                          child: _UserTable(
                                            users: users,
                                            onEditUser: _onEditUser,
                                            onDeleteUser: _confirmAndDeleteUser,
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

class _UserTable extends StatelessWidget {
  const _UserTable({
    required this.users,
    required this.onEditUser,
    required this.onDeleteUser,
  });

  final List<Map<String, dynamic>> users;
  final Future<void> Function(BuildContext context, Map<String, dynamic> user) onEditUser;
  final Future<void> Function(BuildContext context, String userId, String displayName)
      onDeleteUser;

  @override
  Widget build(BuildContext context) {
    return Table(
      border: const TableBorder(
        horizontalInside: BorderSide(color: Color(0xFFE5E7EB)),
        bottom: BorderSide(color: Color(0xFFE5E7EB)),
      ),
      columnWidths: const {
        0: FixedColumnWidth(110), // User ID
        1: FixedColumnWidth(190), // Name
        2: FixedColumnWidth(320), // Email
        3: FixedColumnWidth(160), // User Role
        4: FixedColumnWidth(150), // Created On
        5: FixedColumnWidth(110), // Status
        6: FixedColumnWidth(140), // Actions
      },
      children: [
        // Table header
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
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
          decoration: const BoxDecoration(),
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
            _TableCell(
              '',
              isActions: true,
              userRow: user,
              onEditUser: onEditUser,
              onDeleteUser: onDeleteUser,
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: UserManagementPage._tableFontSize,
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

class _TableCell extends StatelessWidget {
  final String text;
  final bool isLink;
  final bool isActions;
  final Color? textColor;
  final Map<String, dynamic>? userRow;
  final Future<void> Function(BuildContext context, Map<String, dynamic> user)?
      onEditUser;
  final Future<void> Function(BuildContext context, String userId, String displayName)?
      onDeleteUser;

  const _TableCell(
    this.text, {
    this.isLink = false,
    this.isActions = false,
    this.textColor,
    this.userRow,
    this.onEditUser,
    this.onDeleteUser,
  });

  @override
  Widget build(BuildContext context) {
    if (isActions) {
      final row = userRow;
      final id = row?['id']?.toString() ?? '';
      final name = row?['name']?.toString() ?? '';
      return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: row == null || onEditUser == null
                  ? null
                  : () => onEditUser!(context, row),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.edit_outlined,
                color: UserManagementPage._brandRed,
                size: 18,
              ),
            ),
            IconButton(
              onPressed: id.isEmpty || onDeleteUser == null
                  ? null
                  : () => onDeleteUser!(context, id, name),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.delete_outline,
                color: UserManagementPage._brandRed,
                size: 18,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: isLink
          ? GestureDetector(
              onTap: () {},
              child: Text(
                text,
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: UserManagementPage._tableFontSize,
                  decoration: TextDecoration.underline,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            )
          : Text(
              text,
              style: TextStyle(
                fontSize: UserManagementPage._tableFontSize,
                color: textColor ?? const Color(0xFF374151),
              ),
              overflow: TextOverflow.ellipsis,
            ),
    );
  }
}

class _EditUserDialog extends StatefulWidget {
  const _EditUserDialog({required this.user});

  final Map<String, dynamic> user;

  @override
  State<_EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<_EditUserDialog> {
  late final TextEditingController _usernameController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late String _role;
  late String _status;
  late List<String> _roleOptions;
  late List<String> _statusOptions;
  bool _saving = false;

  static const _roles = ['Admin', 'Event Poster', 'User'];
  static const _statuses = ['Active', 'Inactive'];

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _usernameController = TextEditingController(text: u['username']?.toString() ?? '');
    _nameController = TextEditingController(text: u['name']?.toString() ?? '');
    _emailController = TextEditingController(text: u['email']?.toString() ?? '');
    _passwordController = TextEditingController();
    _role = u['role']?.toString() ?? 'User';
    _roleOptions = List<String>.from(_roles);
    if (!_roleOptions.contains(_role)) {
      _roleOptions = [_role, ..._roleOptions];
    }
    _status = u['status']?.toString() ?? 'Active';
    _statusOptions = List<String>.from(_statuses);
    if (!_statusOptions.contains(_status)) {
      _statusOptions = [_status, ..._statusOptions];
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final username = _usernameController.text.trim();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (username.isEmpty || name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username, name, and email are required')),
      );
      return;
    }
    final id = widget.user['id']?.toString() ?? '';
    if (id.isEmpty) return;

    setState(() => _saving = true);
    try {
      await ApiService.put(
        '/users/${Uri.encodeComponent(id)}',
        {
          'username': username,
          'name': name,
          'email': email,
          'role': _role,
          'status': _status,
          'password': _passwordController.text,
        },
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: UserManagementPage._brandRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit user'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                ),
                items: _roleOptions
                    .map((r) => DropdownMenuItem<String>(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _role = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: _statusOptions
                    .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New password (optional)',
                  hintText: 'Leave blank to keep current',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: UserManagementPage._brandRed,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
