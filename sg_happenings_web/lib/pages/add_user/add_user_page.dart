import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class AddUserPage extends StatelessWidget {
  const AddUserPage({
    super.key,
    this.initialUser,
  });

  /// When provided, the page works in "edit" mode.
  /// Expected keys: `id`, `username`, `name`, `email`, `role`, `status`.
  final Map<String, dynamic>? initialUser;

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          const AppSidebar(currentPage: Routes.userManagement),
          const VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          Expanded(child: _MainArea(initialUser: initialUser)),
        ],
      ),
    );
  }
}

class _MainArea extends StatefulWidget {
  const _MainArea({this.initialUser});

  final Map<String, dynamic>? initialUser;

  @override
  State<_MainArea> createState() => _MainAreaState();
}

class _MainAreaState extends State<_MainArea> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _selectedRole;
  String? _selectedStatus;

  final List<String> _userRoles = [
    'Admin',
    'Event Poster',
    'User',
  ];

  final List<String> _userStatuses = [
    'Active',
    'Inactive',
  ];

  bool get _isEdit => (widget.initialUser?['id'] ?? '').toString().trim().isNotEmpty;
  String get _userId => (widget.initialUser?['id'] ?? '').toString().trim();

  @override
  void initState() {
    super.initState();
    final u = widget.initialUser;
    if (u != null) {
      _nameController.text = (u['name'] ?? '').toString();
      _usernameController.text = (u['username'] ?? '').toString();
      _emailController.text = (u['email'] ?? '').toString();
      final role = (u['role'] ?? '').toString();
      if (role.isNotEmpty) _selectedRole = role;
      final status = (u['status'] ?? '').toString();
      _selectedStatus = status.isNotEmpty ? status : 'Active';
    } else {
      _selectedStatus = 'Active';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppTopBar(),
        Expanded(
          child: Container(
            color: AddUserPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    _isEdit ? 'Edit User' : 'Add User',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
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
                                      color: AddUserPage._brandRed,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  Text(
                                    _isEdit ? 'Edit User' : 'Add New User',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      TextFormField(
                                        controller: _nameController,
                                        decoration: const InputDecoration(
                                          labelText: 'Name *',
                                          border: OutlineInputBorder(),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter a name';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _usernameController,
                                        keyboardType: TextInputType.text,
                                        decoration: const InputDecoration(
                                          labelText: 'Username *',
                                          border: OutlineInputBorder(),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return 'Please enter a username';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType: TextInputType.emailAddress,
                                        decoration: const InputDecoration(
                                          labelText: 'Email *',
                                          border: OutlineInputBorder(),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter an email';
                                          }
                                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                              .hasMatch(value)) {
                                            return 'Please enter a valid email';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      DropdownButtonFormField<String>(
                                        initialValue: _selectedRole,
                                        decoration: const InputDecoration(
                                          labelText: 'User role *',
                                          border: OutlineInputBorder(),
                                        ),
                                        items: _userRoles
                                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                            .toList(),
                                        onChanged: (value) {
                                          setState(() => _selectedRole = value);
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please select a role';
                                          }
                                          return null;
                                        },
                                      ),
                                      if (_isEdit) ...[
                                        const SizedBox(height: 16),
                                        DropdownButtonFormField<String>(
                                          initialValue: _selectedStatus,
                                          decoration: const InputDecoration(
                                            labelText: 'Status *',
                                            border: OutlineInputBorder(),
                                          ),
                                          items: _userStatuses
                                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                              .toList(),
                                          onChanged: (value) {
                                            setState(() => _selectedStatus = value);
                                          },
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Please select a status';
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: true,
                                        decoration: InputDecoration(
                                          labelText: _isEdit ? 'Password (optional)' : 'Password *',
                                          border: const OutlineInputBorder(),
                                          hintText: _isEdit ? 'Leave blank to keep current' : null,
                                        ),
                                        validator: (value) {
                                          if (!_isEdit && (value == null || value.isEmpty)) {
                                            return 'Please enter a password';
                                          }
                                          if (_isEdit && (value == null || value.isEmpty)) {
                                            return null;
                                          }
                                          if (value == null || value.length < 6) {
                                            return 'Password must be at least 6 characters';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                              // Action buttons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      if (context.canPop()) {
                                        context.pop();
                                      }
                                    },
                                    child: const Text('Cancel'),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        _handleSubmit();
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AddUserPage._brandRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(_isEdit ? 'Save changes' : 'Submit'),
                                  ),
                                ],
                              ),
                            ],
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
    );
  }

  Future<void> _handleSubmit() async {
    try {
      if (_selectedRole == null || _selectedRole!.trim().isEmpty) {
        throw Exception('Please select a role');
      }

      if (_isEdit) {
        await ApiService.put('/users/${Uri.encodeComponent(_userId)}', {
          'username': _usernameController.text.trim(),
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'role': _selectedRole!,
          'status': (_selectedStatus ?? 'Active'),
          'password': _passwordController.text,
        });
        if (!mounted) return;
        if (context.canPop()) {
          context.pop(true);
        } else {
          context.go(Routes.userManagement);
        }
        return;
      }

      await ApiService.post('/users', {
        'username': _usernameController.text.trim(),
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
        'role': _selectedRole!,
      });
      if (!mounted) return;
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(Routes.userManagement);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AddUserPage._brandRed,
        ),
      );
    }
  }
}
