import 'dart:convert';
import 'package:responsi_prak_mobile/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:responsi_prak_mobile/models/product_model.dart';

class CartService {
  static const _keyCart = "cart";

  Future<List<ProductModel>> getAllCart() async {
    final List<String> rawIds = await _getRawCart();
    final List<ProductModel> cart = [];

    for (String idStr in rawIds) {
      final Map<String, dynamic> map = jsonDecode(idStr);

      final product = ProductModel.fromCompact(map);

      cart.add(product);
    }
    return cart;
  }

  Future<List<String>> _getRawCart() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyCart) ?? [];
  }

  Future<List<ProductModel>> getCart() async {
    final raw = await _getRawCart();

    return raw.map((str) {
      final map = jsonDecode(str);
      return ProductModel.fromCompact(map);
    }).toList();
  }

  Future<bool> isCart(int id) async {
    final raw = await _getRawCart();

    return raw.any((str) {
      final map = jsonDecode(str);
      return map["id"] == id;
    });
  }

  Future<void> toggleCart(ProductModel product) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_keyCart) ?? [];
    final productId = product.id;

    final indexToRemove = raw.indexWhere((str) {
      final map = jsonDecode(str);
      return map["id"] == productId;
    });

    if (indexToRemove != -1) {
      raw.removeAt(indexToRemove);
    } else {
      raw.add(jsonEncode(product.toJsonCompact()));
    }

    await prefs.setStringList(_keyCart, raw);
  }
}
