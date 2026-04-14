import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/sale_state.dart';
import '../widgets/product_grid.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/total_summary_card.dart';
import '../widgets/customer_selector.dart';
import '../../style/app_style.dart';

class PosTabletView extends StatelessWidget {
  const PosTabletView({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Catalog side (60%)
        const Expanded(
          flex: 6,
          child: Scaffold(
            appBar: CatalogAppBar(),
            body: ProductGrid(),
          ),
        ),
        // Cart side (40%)
        Expanded(
          flex: 4,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(left: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                const CartHeader(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppStyle.spaceM),
                  child: CustomerSelector(),
                ),
                const Expanded(child: CartItemList()),
                TotalSummaryCard(
                  onAction: () => context.read<SaleBloc>().add(StartCheckout()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CatalogAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CatalogAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(
        'Catalog',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.search),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class CartHeader extends StatelessWidget {
  const CartHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Current Sale',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          TextButton.icon(
            onPressed: () => context.read<SaleBloc>().add(ClearSale()),
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
            label: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class CartItemList extends StatelessWidget {
  const CartItemList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        if (state.items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_basket_outlined,
                    size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Your cart is empty',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: state.items.length,
          itemBuilder: (context, index) {
            final item = state.items[index];
            return CartItemTile(
              item: item,
              onUpdateQuantity: (q) => context.read<SaleBloc>().add(
                    UpdateQuantity(item.productId, q),
                  ),
              onRemove: () => context.read<SaleBloc>().add(
                    RemoveItem(item.productId),
                  ),
            );
          },
        );
      },
    );
  }
}
