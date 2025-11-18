import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class CartService {
  static const _keyCart = "cart";

  Future<List<String>> _getRawCart() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyCart) ?? [];
  }

  Future<List<ProductModel>> getCart() async {
    final raw = await _getRawCart();

    return raw.map((str) {
      try {
        final map = jsonDecode(str);
        return ProductModel.fromCompact(map);
      } catch (e) {
        print("Error parsing cart item: $e. Returning default model.");
        return ProductModel.fromCompact({});
      }
    }).toList();
  }

  Future<bool> isCart(int id) async {
    final raw = await _getRawCart();

    return raw.any((str) {
      try {
        final map = jsonDecode(str);
        return map["id"] == id;
      } catch (e) {
        return false;
      }
    });
  }

  Future<void> toggleCart(ProductModel product) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> raw = prefs.getStringList(_keyCart) ?? [];
    final productId = product.id;

    final indexToRemove = raw.indexWhere((str) {
      try {
        final map = jsonDecode(str);
        return map["id"] == productId;
      } catch (e) {
        return false;
      }
    });

    if (indexToRemove != -1) {
      raw.removeAt(indexToRemove);
    } else {
      raw.add(jsonEncode(product.toJsonCompact()));
    }

    await prefs.setStringList(_keyCart, raw);
  }
}
