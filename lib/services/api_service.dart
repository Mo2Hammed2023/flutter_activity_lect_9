import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../data/local_storage.dart';

class ApiService {
  static const String baseUrl = 'https://fakestoreapi.com';
  
  // جلب جميع المنتجات من الـ API
  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/products'))
          .timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final products = data.map((json) => Product.fromJson(json)).toList();
        
        // حفظ آخر استجابة ناجحة (للوضع Offline)
        await LocalStorage.saveLastProductsResponse(products);
        
        return products;
      } else {
        throw Exception('فشل في تحميل المنتجات');
      }
    } catch (e) {
      // محاولة تحميل آخر بيانات محفوظة عند فشل الاتصال
      final cachedProducts = await LocalStorage.getLastProductsResponse();
      if (cachedProducts != null && cachedProducts.isNotEmpty) {
        return cachedProducts;
      }
      rethrow; // إعادة رمي الخطأ بدلاً من إرجاع null
    }
  }
  
  // جلب منتج واحد حسب ID
  static Future<Product> fetchProductById(int id) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/products/$id'))
          .timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      } else {
        throw Exception('فشل في تحميل تفاصيل المنتج');
      }
    } catch (e) {
      // محاولة البحث في المنتجات المخزنة محلياً
      final cachedProducts = await LocalStorage.getLastProductsResponse();
      if (cachedProducts != null) {
        for (final product in cachedProducts) {
          if (product.id == id.toString()) {
            return product;
          }
        }
      }
      throw Exception('فشل في تحميل تفاصيل المنتج: $e');
    }
  }
}