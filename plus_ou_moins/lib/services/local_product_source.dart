import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/product.dart';
import 'product_source.dart';

class LocalProductSource implements ProductSource {
  static const String _assetPath = 'assets/products.json';

  @override
  Future<List<Product>> loadProducts() async {
    try {
      final jsonString = await rootBundle.loadString(_assetPath);
      final json = jsonDecode(jsonString);
      
     
      final List<dynamic> productList = json is Map ? json['products'] : json;
      
      return productList
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Erreur chargement produits locaux: $e');
    }
  }
}
