import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:responsi_prak_mobile/models/product_model.dart';

class ApiService {
  static const baseUrl = "https://fakestoreapi.com";

  Future<List<ProductModel>> fetchProducts() async {
    final url = Uri.parse("$baseUrl/products");
    try {
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => ProductModel.fromJson(e)).toList();
      } else {
        throw Exception(
          'Failed to load products. Status Code: ${res.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Connection error while fetching products: $e');
    }
  }

  Future<ProductModel?> fetchProductsDetail(int id) async {
    final url = Uri.parse("$baseUrl/products/$id");

    try {
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(res.body);

        return ProductModel.fromJson(data);
      } else if (res.statusCode == 404) {
        return null;
      } else {
        throw Exception(
          'Failed to load product detail for ID $id. Status Code: ${res.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Connection error while fetching product detail: $e');
    }
  }
}
