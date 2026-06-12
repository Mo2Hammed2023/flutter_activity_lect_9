import 'package:flutter/material.dart';
import '../widgets/category_card.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    final categories = [
      {'name': 'إلكترونيات', 'id': 'electronics', 'icon': Icons.devices, 'color': Colors.blue},
      {'name': 'ملابس', 'id': 'clothing', 'icon': Icons.checkroom, 'color': Colors.green},
      {'name': 'كتب', 'id': 'books', 'icon': Icons.menu_book, 'color': Colors.orange},
    ];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('التصنيفات'),
        centerTitle: true,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 140, // Fixed height to prevent bottom overflow
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final category = categories[index];
                  return CategoryCard(
                    categoryName: category['name'] as String,
                    categoryId: category['id'] as String,
                    icon: category['icon'] as IconData,
                    color: category['color'] as Color,
                  );
                },
                childCount: categories.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}