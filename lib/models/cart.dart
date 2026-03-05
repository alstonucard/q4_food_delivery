import 'package:flutter/foundation.dart';
import 'menu_item.dart';
import 'restaurant.dart';

class CartEntry {
  final MenuItem item;
  int quantity;

  CartEntry({required this.item, this.quantity = 1});
}

class Cart extends ChangeNotifier {
  Restaurant? _restaurant;
  final List<CartEntry> _entries = [];

  Restaurant? get restaurant => _restaurant;
  List<CartEntry> get entries => List.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;
  int get totalItems => _entries.fold(0, (sum, e) => sum + e.quantity);

  double get subtotal =>
      _entries.fold(0.0, (sum, e) => sum + e.item.price * e.quantity);

  double get deliveryFee => _restaurant?.deliveryFee ?? 0.0;

  double get total => subtotal + deliveryFee;

  int quantityOf(MenuItem item) {
    final idx = _entries.indexWhere((e) => e.item.id == item.id);
    return idx >= 0 ? _entries[idx].quantity : 0;
  }

  void add(MenuItem item, Restaurant restaurant) {
    // Clear cart if switching restaurants
    if (_restaurant != null && _restaurant!.id != restaurant.id) {
      _entries.clear();
    }
    _restaurant = restaurant;

    final idx = _entries.indexWhere((e) => e.item.id == item.id);
    if (idx >= 0) {
      _entries[idx].quantity++;
    } else {
      _entries.add(CartEntry(item: item));
    }
    notifyListeners();
  }

  void remove(MenuItem item) {
    final idx = _entries.indexWhere((e) => e.item.id == item.id);
    if (idx >= 0) {
      if (_entries[idx].quantity > 1) {
        _entries[idx].quantity--;
      } else {
        _entries.removeAt(idx);
      }
      if (_entries.isEmpty) _restaurant = null;
    }
    notifyListeners();
  }

  void removeAll(MenuItem item) {
    _entries.removeWhere((e) => e.item.id == item.id);
    if (_entries.isEmpty) _restaurant = null;
    notifyListeners();
  }

  void clear() {
    _entries.clear();
    _restaurant = null;
    notifyListeners();
  }
}
