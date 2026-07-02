import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/domain/repositories/shop_repository.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/shop_providers.dart';

class MenuItemWithCategory {
  const MenuItemWithCategory({
    required this.item,
    required this.categoryName,
  });

  final MenuItem item;
  final String categoryName;
}

List<MenuItemWithCategory> flattenMenuItems(List<MenuCategory> categories) {
  return categories
      .expand(
        (category) => category.items.map(
          (item) => MenuItemWithCategory(
            item: item,
            categoryName: category.name,
          ),
        ),
      )
      .toList();
}

class MenuController extends StateNotifier<AsyncValue<void>> {
  MenuController(this._repository) : super(const AsyncData(null));

  final ShopRepository _repository;

  Future<String?> resolveOrCreateCategoryId({
    required String shopId,
    required String categoryName,
    required List<MenuCategory> categories,
  }) async {
    final trimmed = categoryName.trim();
    if (trimmed.isEmpty) return null;

    for (final category in categories) {
      if (category.name.toLowerCase() == trimmed.toLowerCase()) {
        return category.id;
      }
    }

    final created = await _repository.createMenuCategory(shopId, {
      'name': trimmed,
      'sortOrder': categories.length,
    });
    return created.id;
  }

  Future<MenuItem?> createMenuItem({
    required String shopId,
    required String categoryName,
    required List<MenuCategory> categories,
    required Map<String, dynamic> itemData,
  }) async {
    state = const AsyncLoading();
    MenuItem? result;

    state = await AsyncValue.guard(() async {
      final categoryId = await resolveOrCreateCategoryId(
        shopId: shopId,
        categoryName: categoryName,
        categories: categories,
      );
      if (categoryId == null) {
        throw StateError('Category is required');
      }

      result = await _repository.createMenuItem(shopId, {
        ...itemData,
        'categoryId': categoryId,
      });
    });

    return state.hasError ? null : result;
  }

  Future<MenuItem?> updateMenuItem({
    required String shopId,
    required String itemId,
    required String categoryName,
    required List<MenuCategory> categories,
    required Map<String, dynamic> itemData,
  }) async {
    state = const AsyncLoading();
    MenuItem? result;

    state = await AsyncValue.guard(() async {
      final categoryId = await resolveOrCreateCategoryId(
        shopId: shopId,
        categoryName: categoryName,
        categories: categories,
      );
      if (categoryId == null) {
        throw StateError('Category is required');
      }

      result = await _repository.updateMenuItem(itemId, {
        ...itemData,
        'categoryId': categoryId,
      });
    });

    return state.hasError ? null : result;
  }

  Future<bool> deleteMenuItem(String itemId) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.deleteMenuItem(itemId));
    return !state.hasError;
  }
}

final menuControllerProvider =
    StateNotifierProvider<MenuController, AsyncValue<void>>((ref) {
  return MenuController(ref.watch(shopRepositoryProvider));
});
