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
      id: json['id'] as String,
      ownerId: json['ownerId'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      merchantUpi: json['merchantUpi'] as String?,
      qrData: json['qrData'] as String?,
      phone: json['phone'] as String?,
      imageUrl: json['imageUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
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
            ?.map((e) => MenuCategory.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return ShopDetail(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      merchantUpi: json['merchantUpi'] as String?,
      qrData: json['qrData'] as String?,
      phone: json['phone'] as String?,
      imageUrl: json['imageUrl'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      categories: categories,
    );
  }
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
            ?.map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return MenuCategory(
      id: json['id'] as String,
      shopId: json['shopId'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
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
      id: json['id'] as String,
      shopId: json['shopId'] as String,
      categoryId: json['categoryId'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      available: json['available'] as bool? ?? true,
      popular: json['popular'] as bool? ?? false,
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
      menuItemId: json['menuItemId'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      available: json['available'] as bool? ?? true,
      popular: json['popular'] as bool? ?? false,
      orderCount: (json['orderCount'] as num?)?.toInt() ?? 0,
      lastOrderedAt: json['lastOrderedAt'] != null
          ? DateTime.parse(json['lastOrderedAt'] as String)
          : null,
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
