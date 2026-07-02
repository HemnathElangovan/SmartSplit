import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';

class ShopRemoteDataSource {
  ShopRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PageResponse<Shop>> listShops({
    String? name,
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/shops',
      queryParameters: {
        'page': page,
        'size': size,
        if (name != null && name.isNotEmpty) 'name': name,
      },
    );
    return parsePageData(response.data, Shop.fromJson);
  }

  Future<PageResponse<Shop>> searchShops(
    String query, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/shops/search',
      queryParameters: {'q': query, 'page': page, 'size': size},
    );
    return parsePageData(response.data, Shop.fromJson);
  }

  Future<ShopDetail> getShop(String id) async {
    final response = await _dio.get('/api/v1/shops/$id');
    return parseData(response.data, ShopDetail.fromJson);
  }

  Future<Shop> createShop(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/shops', data: data);
    return parseData(response.data, Shop.fromJson);
  }

  Future<Shop> updateShop(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/api/v1/shops/$id', data: data);
    return parseData(response.data, Shop.fromJson);
  }

  Future<void> deleteShop(String id) async {
    final response = await _dio.delete('/api/v1/shops/$id');
    parseVoidData(response.data);
  }

  Future<List<MenuCategory>> getShopMenu(String id) async {
    final response = await _dio.get('/api/v1/shops/$id/menu');
    return parseListData(response.data, MenuCategory.fromJson);
  }

  Future<List<FrequentlyOrderedItem>> getFrequentlyOrderedItems(
    String shopId,
  ) async {
    final response = await _dio.get('/api/v1/shops/$shopId/orders/frequent');
    return parseListData(response.data, FrequentlyOrderedItem.fromJson);
  }

  Future<MenuCategory> createMenuCategory(
    String shopId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post(
      '/api/v1/shops/$shopId/menu/categories',
      data: data,
    );
    return parseData(response.data, MenuCategory.fromJson);
  }

  Future<MenuItem> createMenuItem(
    String shopId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post(
      '/api/v1/shops/$shopId/menu/items',
      data: data,
    );
    return parseData(response.data, MenuItem.fromJson);
  }

  Future<MenuItem> updateMenuItem(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put(
      '/api/v1/shops/menu/items/$itemId',
      data: data,
    );
    return parseData(response.data, MenuItem.fromJson);
  }

  Future<void> deleteMenuItem(String itemId) async {
    final response = await _dio.delete('/api/v1/shops/menu/items/$itemId');
    parseVoidData(response.data);
  }
}
