import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/shop_provider.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/filtered_products_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة مزود الحالة قبل تشغيل التطبيق
  final shopProvider = ShopProvider();
  await shopProvider.initializeApp();

  runApp(MyApp(shopProvider: shopProvider));
}

class MyApp extends StatelessWidget {
  final ShopProvider shopProvider;

  const MyApp({super.key, required this.shopProvider});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: Brightness.light,
    );

    return ChangeNotifierProvider.value(
      value: shopProvider,
      child: MaterialApp(
        title: 'متجر تك',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar', 'SA'),
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colorScheme,
          fontFamily: 'Cairo',
          textTheme: TextTheme(
            headlineSmall: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            titleLarge: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            titleMedium: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            titleSmall: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            bodyMedium: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: colorScheme.onSurface.withValues(alpha: 0.8),
            ),
            bodySmall: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            elevation: 0,
            centerTitle: true,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/cart': (context) => const CartScreen(),
          '/favorites': (context) => const FavoritesScreen(),
          '/categories': (context) => const CategoriesScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/filtered') {
            final args = settings.arguments as Map<String, String>;
            return MaterialPageRoute(
              builder: (context) => FilteredProductsScreen(
                categoryId: args['categoryId']!,
                categoryName: args['categoryName']!,
              ),
            );
          }
          return null;
        },
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
      ),
    );
  }
}
