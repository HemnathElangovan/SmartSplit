import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/shops/data/datasources/shop_remote_datasource.dart';
import 'package:smartsplit_app/features/shops/data/repositories/shop_repository_impl.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';
import 'package:smartsplit_app/features/shops/domain/repositories/shop_repository.dart';

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return ShopRepositoryImpl(ShopRemoteDataSource(ref.watch(dioProvider)));
});

final shopsListProvider =
    FutureProvider.autoDispose<PageResponse<Shop>>((ref) async {
  final repo = ref.watch(shopRepositoryProvider);
  return repo.listShops();
});

final shopsSearchProvider = FutureProvider.autoDispose
    .family<PageResponse<Shop>, String>((ref, query) async {
  if (query.trim().isEmpty) return PageResponse.empty<Shop>();
  final repo = ref.watch(shopRepositoryProvider);
  return repo.searchShops(query.trim());
});

final shopDetailProvider =
    FutureProvider.autoDispose.family<ShopDetail, String>((ref, id) async {
  final repo = ref.watch(shopRepositoryProvider);
  return repo.getShop(id);
});

final shopMenuProvider =
    FutureProvider.autoDispose.family<List<MenuCategory>, String>((ref, shopId) async {
  final repo = ref.watch(shopRepositoryProvider);
  return repo.getShopMenu(shopId);
});

final frequentOrdersProvider = FutureProvider.autoDispose
    .family<List<FrequentlyOrderedItem>, String>((ref, shopId) async {
  final repo = ref.watch(shopRepositoryProvider);
  return repo.getFrequentlyOrderedItems(shopId);
});

class ShopController extends StateNotifier<AsyncValue<void>> {
  ShopController(this._repository) : super(const AsyncData(null));

  final ShopRepository _repository;

  Future<Shop?> createShop(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    Shop? result;
    state = await AsyncValue.guard(() async {
      result = await _repository.createShop(data);
    });
    return state.hasError ? null : result;
  }

  Future<Shop?> updateShop(String id, Map<String, dynamic> data) async {
    state = const AsyncLoading();
    Shop? result;
    state = await AsyncValue.guard(() async {
      result = await _repository.updateShop(id, data);
    });
    return state.hasError ? null : result;
  }

  Future<void> deleteShop(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.deleteShop(id));
  }
}

final shopControllerProvider =
    StateNotifierProvider<ShopController, AsyncValue<void>>((ref) {
  return ShopController(ref.watch(shopRepositoryProvider));
});
