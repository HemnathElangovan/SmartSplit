import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';

class ShopFormScreen extends ConsumerStatefulWidget {
  const ShopFormScreen({super.key, this.shopId});

  final String? shopId;

  bool get isEditing => shopId != null;

  @override
  ConsumerState<ShopFormScreen> createState() => _ShopFormScreenState();
}

class _ShopFormScreenState extends ConsumerState<ShopFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _upiController = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  void _loadExisting() {
    if (!widget.isEditing || _loaded) return;
    final shopAsync = ref.read(shopDetailProvider(widget.shopId!));
    shopAsync.whenData((shop) {
      if (_loaded) return;
      _nameController.text = shop.name;
      _descriptionController.text = shop.description ?? '';
      _addressController.text = shop.address ?? '';
      _phoneController.text = shop.phone ?? '';
      _upiController.text = shop.merchantUpi ?? '';
      _loaded = true;
    });
  }

  Map<String, dynamic> _buildData() => {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        'address': _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        'merchantUpi': _upiController.text.trim().isEmpty
            ? null
            : _upiController.text.trim(),
      };

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = _buildData();
    final controller = ref.read(shopControllerProvider.notifier);

    if (widget.isEditing) {
      final shop = await controller.updateShop(widget.shopId!, data);
      if (!mounted) return;
      if (shop == null) {
        _showError();
        return;
      }
      ref.invalidate(shopDetailProvider(widget.shopId!));
      ref.invalidate(shopsListProvider);
      context.pop();
    } else {
      final shop = await controller.createShop(data);
      if (!mounted) return;
      if (shop == null) {
        _showError();
        return;
      }
      ref.invalidate(shopsListProvider);
      context.go('/shops/${shop.id}');
    }
  }

  void _showError() {
    final state = ref.read(shopControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(state.error.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing) {
      ref.listen(shopDetailProvider(widget.shopId!), (_, __) => _loadExisting());
      _loadExisting();
    }

    final isLoading = ref.watch(shopControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Shop' : 'Add Shop'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Shop Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _upiController,
                decoration: const InputDecoration(labelText: 'Merchant UPI'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.isEditing ? 'Save Changes' : 'Create Shop'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
