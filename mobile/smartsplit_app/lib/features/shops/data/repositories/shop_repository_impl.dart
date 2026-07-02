import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/shops/data/datasources/shop_remote_datasource.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/domain/repositories/shop_repository.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(this._remote);

  final ShopRemoteDataSource _remote;

  @override
  Future<PageResponse<Shop>> listShops({
    String? name,
    int page = 0,
    int size = 20,
  }) =>
      _remote.listShops(name: name, page: page, size: size);

  @override
  Future<PageResponse<Shop>> searchShops(String query,
          {int page = 0, int size = 20}) =>
      _remote.searchShops(query, page: page, size: size);

  @override
  Future<ShopDetail> getShop(String id) => _remote.getShop(id);

  @override
  Future<Shop> createShop(Map<String, dynamic> data) =>
      _remote.createShop(data);

  @override
  Future<Shop> updateShop(String id, Map<String, dynamic> data) =>
      _remote.updateShop(id, data);

  @override
  Future<void> deleteShop(String id) => _remote.deleteShop(id);

  @override
  Future<List<MenuCategory>> getShopMenu(String id) =>
      _remote.getShopMenu(id);

  @override
  Future<List<FrequentlyOrderedItem>> getFrequentlyOrderedItems(
    String shopId,
  ) =>
      _remote.getFrequentlyOrderedItems(shopId);

  @override
  Future<MenuCategory> createMenuCategory(
    String shopId,
    Map<String, dynamic> data,
  ) =>
      _remote.createMenuCategory(shopId, data);

  @override
  Future<MenuItem> createMenuItem(String shopId, Map<String, dynamic> data) =>
      _remote.createMenuItem(shopId, data);

  @override
  Future<MenuItem> updateMenuItem(String itemId, Map<String, dynamic> data) =>
      _remote.updateMenuItem(itemId, data);

  @override
  Future<void> deleteMenuItem(String itemId) => _remote.deleteMenuItem(itemId);
}
