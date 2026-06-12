class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imagePath; // ستستخدم كـ imageUrl من API
  final String category;
  final String categoryId;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.category,
    required this.categoryId,
  });

  // تحويل JSON إلى Product
  factory Product.fromJson(Map<String, dynamic> json) {
    // تحويل الـ API من FakeStoreAPI إلى هيكل منتجنا
    return Product(
      id: json['id'].toString(),
      name: json['title'] ?? 'No title',
      description: json['description'] ?? 'No description',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imagePath: json['image'] ?? 'assets/images/placeholder.jpg',
      category: _mapCategoryName(json['category'] ?? ''),
      categoryId: _mapCategoryId(json['category'] ?? ''),
    );
  }

  // تحويل Product إلى JSON (للحفظ المحلي)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imagePath': imagePath,
      'category': category,
      'categoryId': categoryId,
    };
  }

  // دالة لتحويل اسم التصنيف من API
  static String _mapCategoryName(String apiCategory) {
    switch (apiCategory.toLowerCase()) {
      case "men's clothing":
        return 'ملابس رجالية';
      case "women's clothing":
        return 'ملابس نسائية';
      case "electronics":
        return 'إلكترونيات';
      case "jewelery":
        return 'مجوهرات';
      default:
        return apiCategory;
    }
  }

  static String _mapCategoryId(String apiCategory) {
    switch (apiCategory.toLowerCase()) {
      case "men's clothing":
        return 'clothing';
      case "women's clothing":
        return 'clothing';
      case "electronics":
        return 'electronics';
      case "jewelery":
        return 'jewelery';
      default:
        return 'other';
    }
  }
}
