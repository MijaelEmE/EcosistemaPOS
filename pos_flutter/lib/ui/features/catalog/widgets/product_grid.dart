import 'package:flutter/material.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/ui/shared/widgets/product_tile.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onProductTap;

  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisExtent: 220,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductTile(
          name: product.name,
          price: '\$${(product.priceCents / 100).toStringAsFixed(2)}',
          // imageUrl: product.imageUrl, // Add if product has imageUrl
          onTap: () => onProductTap(product),
        );
      },
    );
  }
}
