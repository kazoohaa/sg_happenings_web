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
                  // Page title
                  Text(
                    _isEdit ? 'Edit User' : 'Add User',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF374151),
                    ),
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
                              const SizedBox(height: 32),
                              // Form fields
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      // Name field
                                      _FormField(
                                        label: 'Name',
                                        isRequired: true,
                                        controller: _nameController,
                                        hintText: 'Enter Name',
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter a name';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                      _FormField(
                                        label: 'Username',
                                        isRequired: true,
                                        controller: _usernameController,
                                        hintText: 'Enter Username',
                                        keyboardType: TextInputType.text,
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return 'Please enter a username';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                      // Email field
                                      _FormField(
                                        label: 'Email',
                                        isRequired: true,
                                        controller: _emailController,
                                        hintText: 'Enter Email',
                                        keyboardType: TextInputType.emailAddress,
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
                                      const SizedBox(height: 24),
                                      // User Role dropdown
                                      _DropdownField(
                                        label: 'User Role',
                                        isRequired: true,
                                        value: _selectedRole,
                                        items: _userRoles,
                                        hintText: 'Select Role',
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedRole = value;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please select a role';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                      if (_isEdit) ...[
                                        _DropdownField(
                                          label: 'Status',
                                          isRequired: true,
                                          value: _selectedStatus,
                                          items: _userStatuses,
                                          hintText: 'Select Status',
                                          onChanged: (value) {
                                            setState(() {
                                              _selectedStatus = value;
                                            });
                                          },
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Please select a status';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 24),
                                      ],
                                      // Password field (optional in edit)
                                      _FormField(
                                        label: 'Password',
                                        isRequired: !_isEdit,
                                        controller: _passwordController,
                                        hintText: _isEdit ? 'Leave blank to keep current' : 'Enter Password',
                                        isPassword: true,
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
                                  OutlinedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF6B7280),
                                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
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

class _FormField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final bool isPassword;
  final String? Function(String?)? validator;

  const _FormField({
    required this.label,
    required this.isRequired,
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.isPassword = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${isRequired ? ' *' : ''}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isPassword,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFFD4A3A)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final String? value;
  final List<String> items;
  final String hintText;
  final Function(String?)? onChanged;
  final String? Function(String?)? validator;

  const _DropdownField({
    required this.label,
    required this.isRequired,
    required this.value,
    required this.items,
    required this.hintText,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${isRequired ? ' *' : ''}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFFD4A3A)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            suffixIcon: const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ),
      ],
    );
  }
}
