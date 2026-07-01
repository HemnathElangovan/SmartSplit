import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/shops/domain/entities/shop.dart';

class CartLineItem {
  const CartLineItem({
    required this.menuItem,
    required this.quantity,
  });

  final MenuItem menuItem;
  final int quantity;

  double get lineTotal => menuItem.price * quantity;

  ExpenseItem toExpenseItem() => ExpenseItem(
        id: menuItem.id,
        name: menuItem.name,
        menuItemId: menuItem.id,
        amount: menuItem.price,
        quantity: quantity,
        lineTotal: lineTotal,
      );

  CartLineItem copyWith({MenuItem? menuItem, int? quantity}) {
    return CartLineItem(
      menuItem: menuItem ?? this.menuItem,
      quantity: quantity ?? this.quantity,
    );
  }
}

class MenuCartState {
  const MenuCartState({this.items = const {}});

  final Map<String, CartLineItem> items;

  List<CartLineItem> get lines => items.values.toList();

  int get totalItems =>
      items.values.fold(0, (sum, line) => sum + line.quantity);

  double get subtotal =>
      items.values.fold(0.0, (sum, line) => sum + line.lineTotal);

  bool get isEmpty => items.isEmpty;

  List<ExpenseItem> toExpenseItems() =>
      lines.map((line) => line.toExpenseItem()).toList();

  MenuCartState copyWith({Map<String, CartLineItem>? items}) {
    return MenuCartState(items: items ?? this.items);
  }
}

class MenuCartNotifier extends StateNotifier<MenuCartState> {
  MenuCartNotifier() : super(const MenuCartState());

  void addItem(MenuItem item) {
    final existing = state.items[item.id];
    final updated = Map<String, CartLineItem>.from(state.items);
    if (existing != null) {
      updated[item.id] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      updated[item.id] = CartLineItem(menuItem: item, quantity: 1);
    }
    state = state.copyWith(items: updated);
  }

  void removeItem(String menuItemId) {
    final existing = state.items[menuItemId];
    if (existing == null) return;
    final updated = Map<String, CartLineItem>.from(state.items);
    if (existing.quantity <= 1) {
      updated.remove(menuItemId);
    } else {
      updated[menuItemId] =
          existing.copyWith(quantity: existing.quantity - 1);
    }
    state = state.copyWith(items: updated);
  }

  void setQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      final updated = Map<String, CartLineItem>.from(state.items);
      updated.remove(menuItemId);
      state = state.copyWith(items: updated);
      return;
    }
    final existing = state.items[menuItemId];
    if (existing == null) return;
    final updated = Map<String, CartLineItem>.from(state.items);
    updated[menuItemId] = existing.copyWith(quantity: quantity);
    state = state.copyWith(items: updated);
  }

  void clear() => state = const MenuCartState();
}

final menuCartProvider =
    StateNotifierProvider.autoDispose<MenuCartNotifier, MenuCartState>(
  (ref) => MenuCartNotifier(),
);
