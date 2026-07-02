import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';

abstract class ShopRepository {
  Future<PageResponse<Shop>> listShops({String? name, int page = 0, int size = 20});
  Future<PageResponse<Shop>> searchShops(String query,
      {int page = 0, int size = 20});
  Future<ShopDetail> getShop(String id);
  Future<Shop> createShop(Map<String, dynamic> data);
  Future<Shop> updateShop(String id, Map<String, dynamic> data);
  Future<void> deleteShop(String id);
  Future<List<MenuCategory>> getShopMenu(String id);
  Future<List<FrequentlyOrderedItem>> getFrequentlyOrderedItems(String shopId);
  Future<MenuCategory> createMenuCategory(
    String shopId,
    Map<String, dynamic> data,
  );
  Future<MenuItem> createMenuItem(String shopId, Map<String, dynamic> data);
  Future<MenuItem> updateMenuItem(String itemId, Map<String, dynamic> data);
  Future<void> deleteMenuItem(String itemId);
}
