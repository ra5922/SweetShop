// lib/models/app_models.dart

// ─── User ────────────────────────────────────────────────────────────────────
class AppUser {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String role;
  final String? address;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
    this.address,
    required this.createdAt,
  });

  bool get isOwner => role == 'owner';

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id'] ?? '',
        email: map['email'] ?? '',
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        role: map['role'] ?? 'customer',
        address: map['address'],
        createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'email': email,
        'name': name,
        'phone': phone,
        'role': role,
        'address': address,
        'created_at': createdAt.toIso8601String(),
      };
}

// ─── Product Variant ─────────────────────────────────────────────────────────
class ProductVariant {
  final String weight; // e.g. '250g', '500g', '1kg'
  final double price;

  ProductVariant({required this.weight, required this.price});

  factory ProductVariant.fromMap(Map<String, dynamic> map) => ProductVariant(
        weight: map['weight'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'weight': weight,
        'price': price,
      };
}

// ─── Product ─────────────────────────────────────────────────────────────────
class Product {
  final String id;
  final String name;
  final String description;
  final double price; // base price (used if no variants)
  final String category;
  final String imageUrl;
  final bool isAvailable;
  final int stock;
  final String unit;
  final List<ProductVariant> variants; // multiple weight/price options
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSpecial;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.isAvailable,
    required this.stock,
    required this.unit,
    this.variants = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isSpecial = false,
  });

  bool get hasVariants => variants.isNotEmpty;

  factory Product.fromMap(Map<String, dynamic> map) => Product(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        description: map['description'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        category: map['category'] ?? '',
        imageUrl: map['image_url'] ?? '',
        isAvailable: map['is_available'] ?? true,
        stock: map['stock'] ?? 0,
        unit: map['unit'] ?? 'per piece',
        variants: map['variants'] != null
            ? (map['variants'] as List)
                .map((v) => ProductVariant.fromMap(Map<String, dynamic>.from(v)))
                .toList()
            : [],
        createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(map['updated_at'] ?? DateTime.now().toIso8601String()),
        isSpecial: map['is_special'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'image_url': imageUrl,
        'is_available': isAvailable,
        'stock': stock,
        'unit': unit,
        'variants': variants.map((v) => v.toMap()).toList(),
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_special': isSpecial,
      };

  Product copyWith({
    String? name,
    String? description,
    double? price,
    String? category,
    String? imageUrl,
    bool? isAvailable,
    int? stock,
    String? unit,
    List<ProductVariant>? variants,
    bool? isSpecial,
  }) =>
      Product(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        price: price ?? this.price,
        category: category ?? this.category,
        imageUrl: imageUrl ?? this.imageUrl,
        isAvailable: isAvailable ?? this.isAvailable,
        stock: stock ?? this.stock,
        unit: unit ?? this.unit,
        variants: variants ?? this.variants,
        isSpecial: isSpecial ?? this.isSpecial,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}

// ─── Cart Item ────────────────────────────────────────────────────────────────
class CartItem {
  final Product product;
  int quantity;
  final ProductVariant? selectedVariant; // null = no variant selected

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedVariant,
  });

  double get unitPrice => selectedVariant?.price ?? product.price;
  double get subtotal => unitPrice * quantity;
  String get displayUnit => selectedVariant?.weight ?? product.unit;

  Map<String, dynamic> toOrderItem() => {
        'product_id': product.id,
        'product_name': product.name,
        'product_image': product.imageUrl,
        'price': unitPrice,
        'quantity': quantity,
        'subtotal': subtotal,
        'unit': displayUnit,
        if (selectedVariant != null) 'variant': selectedVariant!.weight,
      };
}

// ─── Order ────────────────────────────────────────────────────────────────────
class Order {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final List<Map<String, dynamic>> items;
  final double totalAmount;
  final String status;
  final String paymentStatus;
  final String paymentId;
  final String deliveryAddress;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    required this.paymentId,
    required this.deliveryAddress,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        id: map['id'] ?? '',
        customerId: map['customer_id'] ?? '',
        customerName: map['customer_name'] ?? '',
        customerPhone: map['customer_phone'] ?? '',
        items: List<Map<String, dynamic>>.from(map['items'] ?? []),
        totalAmount: (map['total_amount'] ?? 0).toDouble(),
        status: map['status'] ?? 'pending',
        paymentStatus: map['payment_status'] ?? 'pending',
        paymentId: map['payment_id'] ?? '',
        deliveryAddress: map['delivery_address'] ?? '',
        notes: map['notes'],
        createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(map['updated_at'] ?? DateTime.now().toIso8601String()),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'customer_id': customerId,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'items': items,
        'total_amount': totalAmount,
        'status': status,
        'payment_status': paymentStatus,
        'payment_id': paymentId,
        'delivery_address': deliveryAddress,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Order Placed';
      case 'confirmed': return 'Confirmed';
      case 'preparing': return 'Being Prepared';
      case 'ready': return 'Ready for Pickup';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return status;
    }
  }
}