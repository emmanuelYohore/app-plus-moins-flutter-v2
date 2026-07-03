import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'product_source.dart';

class ApiProductSource implements ProductSource {
  @override
  Future<List<Product>> loadProducts() async {
    final response = await http.get(
      Uri.parse(
        'https://dummyjson.com/products?limit=50',
      ),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception("Erreur réseau");
    }

    final json = jsonDecode(response.body);
    final List products = json['products'];

    return products
        .map((e) => Product.fromJson(e))
        .toList();
  }
}
