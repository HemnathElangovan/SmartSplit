import 'package:smartsplit_app/core/network/json_utils.dart';

class Shop {
  final String id;
  final String? ownerId;
  final String name;
  final String? description;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? merchantUpi;
  final String? qrData;
  final String? phone;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Shop({
    required this.id,
    this.ownerId,
    required this.name,
    this.description,
    this.address,
    this.latitude,
    this.longitude,
    this.merchantUpi,
    this.qrData,
    this.phone,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: JsonUtils.readString(json['id']),
      ownerId: JsonUtils.readNullableString(json['ownerId']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      address: JsonUtils.readNullableString(json['address']),
      latitude: JsonUtils.readNullableDouble(json['latitude']),
      longitude: JsonUtils.readNullableDouble(json['longitude']),
      merchantUpi: JsonUtils.readNullableString(json['merchantUpi']),
      qrData: JsonUtils.readNullableString(json['qrData']),
      phone: JsonUtils.readNullableString(json['phone']),
      imageUrl: JsonUtils.readNullableString(json['imageUrl']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        if (description != null) 'description': description,
        if (address != null) 'address': address,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (merchantUpi != null) 'merchantUpi': merchantUpi,
        if (qrData != null) 'qrData': qrData,
        if (phone != null) 'phone': phone,
        if (imageUrl != null) 'imageUrl': imageUrl,
      };
}

class ShopDetail extends Shop {
  final List<MenuCategory> categories;

  const ShopDetail({
    required super.id,
    super.ownerId,
    required super.name,
    super.description,
    super.address,
    super.latitude,
    super.longitude,
    super.merchantUpi,
    super.qrData,
    super.phone,
    super.imageUrl,
    super.createdAt,
    super.updatedAt,
    this.categories = const [],
  });

  factory ShopDetail.fromJson(Map<String, dynamic> json) {
    final categories = (json['categories'] as List<dynamic>?)
            ?.map((e) => MenuCategory.fromJson(JsonUtils.readMap(e)))
            .toList() ??
        [];
    return ShopDetail(
      id: JsonUtils.readString(json['id']),
      ownerId: JsonUtils.readNullableString(json['ownerId']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      address: JsonUtils.readNullableString(json['address']),
      latitude: JsonUtils.readNullableDouble(json['latitude']),
      longitude: JsonUtils.readNullableDouble(json['longitude']),
      merchantUpi: JsonUtils.readNullableString(json['merchantUpi']),
      qrData: JsonUtils.readNullableString(json['qrData']),
      phone: JsonUtils.readNullableString(json['phone']),
      imageUrl: JsonUtils.readNullableString(json['imageUrl']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
      categories: categories,
    );
  }

  int get menuItemCount =>
      categories.fold(0, (sum, cat) => sum + cat.items.length);
}

class MenuCategory {
  final String id;
  final String shopId;
  final String name;
  final String? description;
  final int sortOrder;
  final List<MenuItem> items;

  const MenuCategory({
    required this.id,
    required this.shopId,
    required this.name,
    this.description,
    this.sortOrder = 0,
    this.items = const [],
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>?)
            ?.map((e) => MenuItem.fromJson(JsonUtils.readMap(e)))
            .toList() ??
        [];
    return MenuCategory(
      id: JsonUtils.readString(json['id']),
      shopId: JsonUtils.readString(json['shopId']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      sortOrder: JsonUtils.readInt(json['sortOrder']),
      items: items,
    );
  }
}

class MenuItem {
  final String id;
  final String shopId;
  final String? categoryId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool available;
  final bool popular;

  const MenuItem({
    required this.id,
    required this.shopId,
    this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.available = true,
    this.popular = false,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: JsonUtils.readString(json['id']),
      shopId: JsonUtils.readString(json['shopId']),
      categoryId: JsonUtils.readNullableString(json['categoryId']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      price: JsonUtils.readDouble(json['price']),
      imageUrl: JsonUtils.readNullableString(json['imageUrl']),
      available: JsonUtils.readBool(json['available'], fallback: true),
      popular: JsonUtils.readBool(json['popular']),
    );
  }
}

class FrequentlyOrderedItem {
  final String menuItemId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool available;
  final bool popular;
  final int orderCount;
  final DateTime? lastOrderedAt;

  const FrequentlyOrderedItem({
    required this.menuItemId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.available = true,
    this.popular = false,
    this.orderCount = 0,
    this.lastOrderedAt,
  });

  factory FrequentlyOrderedItem.fromJson(Map<String, dynamic> json) {
    return FrequentlyOrderedItem(
      menuItemId: JsonUtils.readString(json['menuItemId']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      price: JsonUtils.readDouble(json['price']),
      imageUrl: JsonUtils.readNullableString(json['imageUrl']),
      available: JsonUtils.readBool(json['available'], fallback: true),
      popular: JsonUtils.readBool(json['popular']),
      orderCount: JsonUtils.readInt(json['orderCount']),
      lastOrderedAt: JsonUtils.readDateTime(json['lastOrderedAt']),
    );
  }

  MenuItem toMenuItem(String shopId) => MenuItem(
        id: menuItemId,
        shopId: shopId,
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        available: available,
        popular: popular,
      );
}
