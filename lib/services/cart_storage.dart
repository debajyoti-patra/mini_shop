import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';

class CartStorage {
  SharedPreferences? _prefs;
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<Map<int, CartItem>> load() async {
    final raw = _prefs?.getString('mini_shop_cart');
    if (raw == null) return {};
    try {
      final list = jsonDecode(raw) as List;
      final items = list.map(
        (e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)),
      );
      return {for (final item in items) item.product.id: item};
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<int, CartItem> items) async {
    await _prefs?.setString(
      'mini_shop_cart',
      jsonEncode(items.values.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clear() async {
    await _prefs?.remove('mini_shop_cart');
  }
}
