// lib/providers/product_provider.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/app_models.dart';

class ProductProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<Product> _products = [];
  bool _loading = false;
  String _selectedCategory = 'All';

  List<Product> get products => _products;
  bool get loading => _loading;
  String get selectedCategory => _selectedCategory;

  List<String> get categories {
    final cats = _products.map((p) => p.category).toSet().toList();
    cats.sort();
    return ['All', ...cats];
  }

  List<Product> get filteredProducts {
    if (_selectedCategory == 'All') return _products.where((p) => p.isAvailable).toList();
    return _products.where((p) => p.category == _selectedCategory && p.isAvailable).toList();
  }

  List<Product> get allProductsForOwner => _products;

  // 👇 NEW
  List<Product> get todaysSpecialProducts =>
      _products.where((p) => p.isSpecial && p.isAvailable).toList();

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await _supabase
          .from('products')
          .select()
          .order('created_at', ascending: false);
      _products = (data as List).map((e) => Product.fromMap(e)).toList();
    } catch (e) {
      debugPrint('Error fetching products: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> addProduct({
    required String name,
    required String description,
    required double price,
    required String category,
    required String unit,
    required int stock,
    required File imageFile,
  }) async {
    try {
      final id = const Uuid().v4();
      final imageUrl = await _uploadImage(imageFile, id);
      if (imageUrl == null) return 'Image upload failed';

      final product = Product(
        id: id,
        name: name,
        description: description,
        price: price,
        category: category,
        imageUrl: imageUrl,
        isAvailable: true,
        stock: stock,
        unit: unit,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _supabase.from('products').insert(product.toMap());
      _products.insert(0, product);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    String? category,
    String? unit,
    int? stock,
    bool? isAvailable,
    File? imageFile,
  }) async {
    try {
      String? imageUrl;
      if (imageFile != null) {
        imageUrl = await _uploadImage(imageFile, productId);
        if (imageUrl == null) return 'Image upload failed';
      }

      final updates = <String, dynamic>{
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (price != null) 'price': price,
        if (category != null) 'category': category,
        if (unit != null) 'unit': unit,
        if (stock != null) 'stock': stock,
        if (isAvailable != null) 'is_available': isAvailable,
        if (imageUrl != null) 'image_url': imageUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('products').update(updates).eq('id', productId);
      await fetchProducts();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteProduct(String productId) async {
    try {
      await _supabase.from('products').delete().eq('id', productId);
      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // 👇 NEW
  Future<String?> toggleSpecial({
    required String productId,
    required bool isSpecial,
  }) async {
    try {
      await _supabase.from('products').update({
        'is_special': isSpecial,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', productId);
      await fetchProducts();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> _uploadImage(File file, String productId) async {
    try {
      final path = 'products/$productId.jpg';
      await _supabase.storage.from('product-images').upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );
      final url = _supabase.storage.from('product-images').getPublicUrl(path);
      return url;
    } catch (e) {
      debugPrint('Upload error: $e');
      return null;
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return filteredProducts;
    final q = query.toLowerCase();
    return _products
        .where((p) =>
            p.isAvailable &&
            (p.name.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q)))
        .toList();
  }
}