import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../data/local_storage.dart';

class ShopProvider extends ChangeNotifier {
  List<Product> _products = [];
  final List<Product> _cart = [];
  List<Product> _favorites = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isOfflineMode = false;

  // Getters
  List<Product> get products => _products;
  List<Product> get cart => _cart;
  List<Product> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isOfflineMode => _isOfflineMode;

  int get cartCount => _cart.length;
  double get totalPrice => _cart.fold(0, (sum, product) => sum + product.price);

  // تحميل المنتجات من API
  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _products.isNotEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await ApiService.fetchProducts();
      _isOfflineMode = false;
      await LocalStorage.setOfflineMode(false);
    } catch (e) {
      _errorMessage = e.toString();
      _isOfflineMode = true;
      await LocalStorage.setOfflineMode(true);

      // محاولة تحميل آخر بيانات مخزنة
      final cachedProducts = await LocalStorage.getLastProductsResponse();
      if (cachedProducts != null && cachedProducts.isNotEmpty) {
        _products = cachedProducts;
        _errorMessage = 'وضع غير متصل - عرض آخر بيانات محفوظة';
      } else {
        _errorMessage = 'فشل في تحميل المنتجات. تأكد من اتصالك بالإنترنت';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // تحميل المفضلة من التخزين المحلي
  Future<void> loadFavoritesFromLocal() async {
    _favorites = await LocalStorage.loadFavorites();
    notifyListeners();
  }

  // إضافة منتج إلى المفضلة (مع حفظ محلي)
  Future<void> addToFavorites(Product product) async {
    if (!_favorites.any((p) => p.id == product.id)) {
      _favorites.add(product);
      await LocalStorage.addToFavorites(product);
      notifyListeners();
    }
  }

  // إزالة منتج من المفضلة (مع حفظ محلي)
  Future<void> removeFromFavorites(Product product) async {
    _favorites.removeWhere((p) => p.id == product.id);
    await LocalStorage.removeFromFavorites(product);
    notifyListeners();
  }

  // التحقق من حالة المفضلة
  Future<bool> isFavorite(Product product) async {
    return _favorites.any((p) => p.id == product.id);
  }

  bool isFavoriteSync(Product product) {
    return _favorites.any((p) => p.id == product.id);
  }

  // إزالة الكل من المفضلة
  Future<void> clearFavorites() async {
    _favorites.clear();
    await LocalStorage.saveFavorites([]);
    notifyListeners();
  }

  // إضافة إلى السلة
  void addToCart(Product product) {
    _cart.add(product);
    notifyListeners();
  }

  // إزالة من السلة
  void removeFromCart(Product product) {
    _cart.remove(product);
    notifyListeners();
  }

  // التحقق من وجود في السلة
  bool isInCart(Product product) {
    return _cart.contains(product);
  }

  // تفريغ السلة
  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // تحديث واجهة المفضلة من أي مكان
  Future<void> syncFavorites() async {
    await loadFavoritesFromLocal();
  }

  // تهيئة التطبيق - تحميل كل شيء
  Future<void> initializeApp() async {
    await Future.wait([
      loadProducts(),
      loadFavoritesFromLocal(),
    ]);
  }
}
