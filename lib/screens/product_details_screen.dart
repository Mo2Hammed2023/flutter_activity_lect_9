import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  bool _isFavorite = false;
  bool _isInCart = false;

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  void _loadStates() {
    // تغيير: أصبحت void بدلاً من Future<void>
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);
    final isFav =
        shopProvider.isFavoriteSync(widget.product); // ✅ استخدام isFavoriteSync
    final isInCrt = shopProvider.isInCart(widget.product);

    setState(() {
      _isFavorite = isFav;
      _isInCart = isInCrt;
    });
  }

  Future<void> _toggleFavorite() async {
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);

    if (_isFavorite) {
      await shopProvider.removeFromFavorites(widget.product);
      setState(() => _isFavorite = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إزالة المنتج من المفضلة'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      await shopProvider.addToFavorites(widget.product);
      setState(() => _isFavorite = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إضافة المنتج إلى المفضلة'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _toggleCart() {
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);

    if (_isInCart) {
      shopProvider.removeFromCart(widget.product);
      setState(() => _isInCart = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إزالة المنتج من السلة'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      shopProvider.addToCart(widget.product);
      setState(() => _isInCart = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إضافة المنتج إلى السلة'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 300,
              width: double.infinity,
              child: Image.network(
                widget.product.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image_not_supported, size: 80),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.product.category,
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('السعر:', style: theme.textTheme.titleMedium),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.product.price.toStringAsFixed(2)} ر.س',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('الوصف:', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _toggleCart,
                          icon: Icon(
                            _isInCart
                                ? Icons.remove_shopping_cart
                                : Icons.add_shopping_cart,
                          ),
                          label: Text(
                            _isInCart ? 'إزالة من السلة' : 'إضافة إلى السلة',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
