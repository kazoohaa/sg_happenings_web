import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../components/app_sidebar.dart';
import '../../components/app_top_bar.dart';
import '../../core/router/routes.dart';
import '../../services/api_service.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static const Color _brandRed = Color(0xFFFD4A3A);
  static const Color _contentBg = Color(0xFFF6F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: const [
          AppSidebar(currentPage: Routes.categories),
          VerticalDivider(width: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          Expanded(child: _CategoriesListMainArea()),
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

  @override
  void initState() {
    super.initState();
    _categoriesFuture = ApiService.get('categories');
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
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _EditCategoryDialog(
        categoryId: categoryId,
        initialName: name,
        initialDescription: description,
      ),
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
        const AppTopBar(),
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
                                    color: CategoriesPage._brandRed,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'List of Categories',
                                    style: TextStyle(
                                      fontSize: 18,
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
                                  child: Container(
                                    height: 40,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: const Color(0xFFD1D5DB)),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: const [
                                        SizedBox(width: 12),
                                        Expanded(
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
                                        Padding(
                                          padding: EdgeInsets.only(right: 8),
                                          child: Icon(Icons.qr_code_scanner, size: 18, color: Color(0xFF9CA3AF)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: CategoriesPage._brandRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Search'),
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
                                          constraints: const BoxConstraints(minWidth: 1000),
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
    return ElevatedButton.icon(
      onPressed: () => onAddPressed(),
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
      icon: Icon(Icons.view_list_rounded, color: CategoriesPage._brandRed, size: 18),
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
      border: TableBorder.all(color: const Color(0xFFE5E7EB)),
      columnWidths: const {
        0: FixedColumnWidth(100),
        1: FixedColumnWidth(160),
        2: FixedColumnWidth(380),
        3: FixedColumnWidth(150),
        4: FixedColumnWidth(120),
        5: FixedColumnWidth(100),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: Color(0xFFF9FAFB),
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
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
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF374151),
              ),
              overflow: TextOverflow.ellipsis,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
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
      padding: const EdgeInsets.all(8),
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
            icon: const Icon(Icons.edit, size: 18, color: Color(0xFFFD4A3A)),
          ),
          IconButton(
            onPressed: categoryId.isEmpty
                ? null
                : () => onDeleteCategory(context, categoryId, categoryName),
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

