import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/models/cart_item.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/search_field.dart';
import 'widgets/product_grid.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state.status == SaleStatus.failure && state.error != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Container(
        color: AppColors.background,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Builder(builder: (context) {
                    return IconButton(
                      icon: const Icon(Icons.menu_rounded,
                          color: AppColors.textPrimary),
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                    );
                  }),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SearchField(
                      onChanged: (query) {
                        context.read<ProductBloc>().add(SearchProducts(query));
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<ProductBloc, ProductState>(
                builder: (context, state) {
                  if (state is ProductLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    );
                  }

                  if (state is ProductError) {
                    return Center(child: Text(state.message));
                  }

                  if (state is ProductLoaded) {
                    if (state.products.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 64,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No se encontraron productos',
                              style: AppTypography.body.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ProductGrid(
                      products: state.products,
                      onProductTap: (product) {
                        context.read<SaleBloc>().add(
                              AddItem(
                                CartItem(
                                  productId: product.id,
                                  name: product.name,
                                  priceCents: product.priceCents,
                                  quantity: 1,
                                ),
                              ),
                            );

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.name} agregado'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.textPrimary,
                          ),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
