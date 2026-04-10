import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/product_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/models/cart_item.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProductError) {
          return Center(child: Text(state.message));
        }

        if (state is ProductLoaded) {
          if (state.products.isEmpty) {
            return const Center(child: Text('No products found'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 0.8,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: state.products.length,
            itemBuilder: (context, index) {
              final product = state.products[index];
              return ProductCard(
                product: product,
                onTap: () {
                  context.read<SaleBloc>().add(
                        AddItem(CartItem(
                          productId: product.id,
                          name: product.name,
                          priceCents: product.priceCents,
                        )),
                      );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      duration: const Duration(milliseconds: 500),
                      behavior: SnackBarBehavior.floating,
                      width: 250,
                    ),
                  );
                },
              );
            },
          );
        }

        return const Center(child: Text('Start searching...'));
      },
    );
  }
}
