import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class LocalStorage {
  static const String _favoritesKey = 'favorites';
  static const String _lastProductsResponse = 'last_products_response';
  static const String _offlineModeKey = 'offline_mode';
  
  // ========== إدارة المفضلة ==========
  
  // حفظ قائمة المفضلة
  static Future<void> saveFavorites(List<Product> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = favorites.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }
  
  // تحميل قائمة المفضلة
  static Future<List<Product>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
    
    return favoritesJson
        .map((jsonString) => Product.fromJson(jsonDecode(jsonString)))
        .toList();
  }
  
  // إضافة منتج إلى المفضلة
  static Future<void> addToFavorites(Product product) async {
    final favorites = await loadFavorites();
    if (!favorites.any((p) => p.id == product.id)) {
      favorites.add(product);
      await saveFavorites(favorites);
    }
  }
  
  // إزالة منتج من المفضلة
  static Future<void> removeFromFavorites(Product product) async {
    final favorites = await loadFavorites();
    favorites.removeWhere((p) => p.id == product.id);
    await saveFavorites(favorites);
  }
  
  // التحقق مما إذا كان المنتج في المفضلة
  static Future<bool> isFavorite(String productId) async {
    final favorites = await loadFavorites();
    return favorites.any((p) => p.id == productId);
  }
  
  // ========== حفظ آخر استجابة من API (للوضع Offline) ==========
  
  static Future<void> saveLastProductsResponse(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final productsJson = products.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_lastProductsResponse, productsJson);
  }
  
  static Future<List<Product>?> getLastProductsResponse() async {
    final prefs = await SharedPreferences.getInstance();
    final productsJson = prefs.getStringList(_lastProductsResponse);
    
    if (productsJson == null || productsJson.isEmpty) return null;
    
    return productsJson
        .map((jsonString) => Product.fromJson(jsonDecode(jsonString)))
        .toList();
  }
  
  // ========== التحقق من وضع Offline ==========
  
  static Future<void> setOfflineMode(bool isOffline) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_offlineModeKey, isOffline);
  }
  
  static Future<bool> getOfflineMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_offlineModeKey) ?? false;
  }
}