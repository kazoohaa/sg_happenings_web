import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../components/empty_state.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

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
                AppSidebar(currentPage: Routes.categories),
                VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
                Expanded(child: _CategoriesListMainArea()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesListMainArea extends StatefulWidget {
  const _CategoriesListMainArea();

  @override
  State<_CategoriesListMainArea> createState() => _CategoriesListMainAreaState();
}

class _CategoriesListMainAreaState extends State<_CategoriesListMainArea> {
  late Future<Map<String, dynamic>> _categoriesFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _categoriesFuture = ApiService.get('categories');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadCategories() {
    setState(() {
      _categoriesFuture = ApiService.get('categories');
    });
  }

  Future<void> _confirmAndDeleteCategory(
    BuildContext context,
    String categoryId,
    String displayName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          displayName.isNotEmpty
              ? 'Remove "$displayName" ($categoryId)? This cannot be undone.'
              : 'Remove category $categoryId? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: CategoriesPage._brandRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ApiService.delete('/categories/${Uri.encodeComponent(categoryId)}');
      if (!mounted) return;
      _reloadCategories();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category deleted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: CategoriesPage._brandRed,
        ),
      );
    }
  }

  Future<void> _onEditCategory(
    BuildContext context,
    String categoryId,
    String name,
    String description,
  ) async {
    final saved = await context.push<bool>(
      Routes.addCategory,
      extra: {
        'id': categoryId,
        'name': name,
        'description': description,
      },
    );
    if (!mounted) return;
    if (saved == true) {
      _reloadCategories();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category updated')),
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
            color: CategoriesPage._contentBg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 30,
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
                                    color: CategoriesPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'List of Categories',
                                    style: TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                ),
                                _AddCategoryButton(
                                  onAddPressed: () async {
                                    final created = await context.push<bool>(Routes.addCategory);
                                    if (!mounted) return;
                                    _reloadCategories();
                                    if (created == true) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Category created')),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 52,
                                    child: TextField(
                                      controller: _searchController,
                                      style: const TextStyle(fontSize: CategoriesPage._uiFontSize),
                                      decoration: InputDecoration(
                                        hintText: 'Type Search',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: CategoriesPage._uiFontSize,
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
                                        fontSize: CategoriesPage._uiFontSize,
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
                                      backgroundColor: CategoriesPage._brandRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 34),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                      textStyle: const TextStyle(
                                        fontSize: CategoriesPage._uiFontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    child: const Text('Search'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Expanded(
                              child: FutureBuilder<Map<String, dynamic>>(
                                future: _categoriesFuture,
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
                                            'Failed to load categories',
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
                                  final raw = (data['categories'] as List?) ?? [];
                                  if (raw.isEmpty) {
                                    return const EmptyState(
                                      title: 'Nothing to see here',
                                      subtitle: 'No categories found yet.',
                                    );
                                  }
                                  final rows = raw.map<Map<String, String>>((e) {
                                    final m = Map<String, dynamic>.from(e as Map);
                                    return {
                                      'id': (m['id'] ?? '').toString(),
                                      'name': (m['name'] ?? '').toString(),
                                      'desc': (m['description'] ?? '').toString(),
                                      'createdBy': (m['created_by'] ?? '').toString(),
                                      'createdOn': (m['created_on'] ?? '').toString(),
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
                                          constraints: const BoxConstraints(minWidth: 1250),
                                          child: _CategoriesTable(
                                            rows: rows,
                                            onEditCategory: _onEditCategory,
                                            onDeleteCategory: _confirmAndDeleteCategory,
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

class _AddCategoryButton extends StatelessWidget {
  const _AddCategoryButton({required this.onAddPressed});

  final Future<void> Function() onAddPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => onAddPressed(),
      style: OutlinedButton.styleFrom(
        foregroundColor: CategoriesPage._brandRed,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
        side: const BorderSide(color: CategoriesPage._brandRed, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontSize: CategoriesPage._uiFontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      icon: const Icon(Icons.view_list_rounded, size: 22),
      label: const Text('Add Category'),
    );
  }
}

class _CategoriesTable extends StatelessWidget {
  const _CategoriesTable({
    required this.rows,
    required this.onEditCategory,
    required this.onDeleteCategory,
  });

  final List<Map<String, String>> rows;
  final Future<void> Function(
    BuildContext context,
    String categoryId,
    String name,
    String description,
  ) onEditCategory;
  final Future<void> Function(BuildContext context, String categoryId, String displayName)
      onDeleteCategory;

  @override
  Widget build(BuildContext context) {
    return Table(
      border: const TableBorder(
        horizontalInside: BorderSide(color: Color(0xFFE5E7EB)),
        bottom: BorderSide(color: Color(0xFFE5E7EB)),
      ),
      columnWidths: const {
        0: FixedColumnWidth(130),
        1: FixedColumnWidth(220),
        2: FixedColumnWidth(520),
        3: FixedColumnWidth(200),
        4: FixedColumnWidth(160),
        5: FixedColumnWidth(140),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
          ),
          children: const [
            _HeaderCell('Category ID'),
            _HeaderCell('Name'),
            _HeaderCell('Description'),
            _HeaderCell('Created By'),
            _HeaderCell('Created On'),
            _HeaderCell('Actions'),
          ],
        ),
        ...rows.map((r) => TableRow(
          decoration: const BoxDecoration(),
          children: [
            _Cell(r['id'] ?? ''),
            _Cell(r['name'] ?? ''),
            _Cell(r['desc'] ?? ''),
            _Cell(r['createdBy'] ?? ''),
            _Cell(r['createdOn'] ?? ''),
            _CategoryRowActions(
              categoryId: r['id'] ?? '',
              categoryName: r['name'] ?? '',
              categoryDescription: r['desc'] ?? '',
              onEditCategory: onEditCategory,
              onDeleteCategory: onDeleteCategory,
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: CategoriesPage._tableFontSize,
                color: Color(0xFF374151),
              ),
              maxLines: 2,
              softWrap: true,
            ),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Text(
        text,
        style: const TextStyle(fontSize: CategoriesPage._tableFontSize, color: Color(0xFF374151)),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _CategoryRowActions extends StatelessWidget {
  const _CategoryRowActions({
    required this.categoryId,
    required this.categoryName,
    required this.categoryDescription,
    required this.onEditCategory,
    required this.onDeleteCategory,
  });

  final String categoryId;
  final String categoryName;
  final String categoryDescription;
  final Future<void> Function(
    BuildContext context,
    String categoryId,
    String name,
    String description,
  ) onEditCategory;
  final Future<void> Function(BuildContext context, String categoryId, String displayName)
      onDeleteCategory;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: categoryId.isEmpty
                ? null
                : () => onEditCategory(
                      context,
                      categoryId,
                      categoryName,
                      categoryDescription,
                    ),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFFFD4A3A)),
          ),
          IconButton(
            onPressed: categoryId.isEmpty
                ? null
                : () => onDeleteCategory(context, categoryId, categoryName),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFFD4A3A)),
          ),
        ],
      ),
    );
  }
}

class _EditCategoryDialog extends StatefulWidget {
  const _EditCategoryDialog({
    required this.categoryId,
    required this.initialName,
    required this.initialDescription,
  });

  final String categoryId;
  final String initialName;
  final String initialDescription;

  @override
  State<_EditCategoryDialog> createState() => _EditCategoryDialogState();
}

class _EditCategoryDialogState extends State<_EditCategoryDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descriptionController = TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a name')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService.put(
        '/categories/${Uri.encodeComponent(widget.categoryId)}',
        {
          'name': name,
          'description': _descriptionController.text.trim(),
        },
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: CategoriesPage._brandRed,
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
      title: const Text('Edit category'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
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
            backgroundColor: CategoriesPage._brandRed,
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

