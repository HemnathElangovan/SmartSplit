import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/menu_providers.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';

class MenuItemFormScreen extends ConsumerStatefulWidget {
  const MenuItemFormScreen({
    super.key,
    required this.shopId,
    this.menuItemId,
    this.initialItem,
    this.initialCategoryName,
  });

  final String shopId;
  final String? menuItemId;
  final MenuItem? initialItem;
  final String? initialCategoryName;

  bool get isEditing => menuItemId != null;

  @override
  ConsumerState<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends ConsumerState<MenuItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _available = true;
  bool _popular = false;
  bool _loaded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _loadExisting(List<MenuCategory> categories) {
    if (!widget.isEditing || _loaded || widget.initialItem == null) return;

    final item = widget.initialItem!;
    _nameController.text = item.name;
    _descriptionController.text = item.description ?? '';
    _priceController.text = item.price.toString();
    _imageUrlController.text = item.imageUrl ?? '';
    _available = item.available;
    _popular = item.popular;

    if (widget.initialCategoryName != null) {
      _categoryController.text = widget.initialCategoryName!;
    } else if (item.categoryId != null) {
      for (final category in categories) {
        if (category.id == item.categoryId) {
          _categoryController.text = category.name;
          break;
        }
      }
    }

    _loaded = true;
  }

  Map<String, dynamic> _buildItemData() {
    final price = double.tryParse(_priceController.text.trim());
    return {
      'name': _nameController.text.trim(),
      if (_descriptionController.text.trim().isNotEmpty)
        'description': _descriptionController.text.trim(),
      'price': price,
      if (_imageUrlController.text.trim().isNotEmpty)
        'imageUrl': _imageUrlController.text.trim(),
      'available': _available,
      'popular': _popular,
    };
  }

  Future<void> _submit(List<MenuCategory> categories) async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid price greater than 0')),
      );
      return;
    }

    final controller = ref.read(menuControllerProvider.notifier);
    final itemData = _buildItemData();

    if (widget.isEditing) {
      final item = await controller.updateMenuItem(
        shopId: widget.shopId,
        itemId: widget.menuItemId!,
        categoryName: _categoryController.text.trim(),
        categories: categories,
        itemData: itemData,
      );
      if (!mounted) return;
      if (item == null) {
        _showError();
        return;
      }
    } else {
      final item = await controller.createMenuItem(
        shopId: widget.shopId,
        categoryName: _categoryController.text.trim(),
        categories: categories,
        itemData: itemData,
      );
      if (!mounted) return;
      if (item == null) {
        _showError();
        return;
      }
    }

    ref.invalidate(shopMenuProvider(widget.shopId));
    ref.invalidate(shopDetailProvider(widget.shopId));
    context.pop();
  }

  void _showError() {
    final state = ref.read(menuControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.error.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuAsync = ref.watch(shopMenuProvider(widget.shopId));
    final isLoading = ref.watch(menuControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Menu Item' : 'Add Menu Item'),
      ),
      body: menuAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (categories) {
          _loadExisting(categories);
          final categoryNames = categories.map((c) => c.name).toList();
          final categoryHint = categoryNames.isEmpty
              ? 'e.g. Appetizers, Main Course'
              : 'Existing: ${categoryNames.join(', ')}';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      hintText: categoryHint,
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Category is required'
                            : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Price'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Price is required';
                      }
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid price greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available'),
                    subtitle: const Text('Show this item on the menu'),
                    value: _available,
                    onChanged: (value) => setState(() => _available = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Popular'),
                    subtitle: const Text('Highlight as a popular item'),
                    value: _popular,
                    onChanged: (value) => setState(() => _popular = value),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Image URL (optional)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isLoading ? null : () => _submit(categories),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(widget.isEditing ? 'Save Changes' : 'Add Item'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
