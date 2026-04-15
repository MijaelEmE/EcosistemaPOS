import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/minimal_button.dart';
import 'package:pos_flutter/ui/features/checkout/checkout_screen.dart';

class CartDrawer extends StatelessWidget {
  const CartDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        return Drawer(
          backgroundColor: AppColors.background,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Carrito', style: AppTypography.header),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: state.items.isEmpty
                      ? Center(
                          child: Text(
                            'El carrito está vacío',
                            style: AppTypography.muted,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.items.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = state.items[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.name, style: AppTypography.body),
                              subtitle: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                        Icons.remove_circle_outline,
                                        size: 20),
                                    onPressed: () {
                                      context.read<SaleBloc>().add(
                                            UpdateQuantity(item.productId,
                                                item.quantity - 1),
                                          );
                                    },
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline,
                                        size: 20),
                                    onPressed: () {
                                      context.read<SaleBloc>().add(
                                            UpdateQuantity(item.productId,
                                                item.quantity + 1),
                                          );
                                    },
                                  ),
                                ],
                              ),
                              trailing: Text(
                                '\$${(item.subtotalCents / 100).toStringAsFixed(2)}',
                                style: AppTypography.body
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                            );
                          },
                        ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      _buildSummaryRow('Subtotal',
                          '\$${(state.grossSubtotalCents / 100).toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _buildSummaryRow('Impuestos (10%)',
                          '\$${(state.taxCents / 100).toStringAsFixed(2)}'),
                      const Divider(height: 24),
                      _buildSummaryRow(
                        'Total',
                        '\$${(state.totalCents / 100).toStringAsFixed(2)}',
                        isBold: true,
                      ),
                      const SizedBox(height: 24),
                      MinimalButton(
                        label: 'COBRAR',
                        onTap: state.items.isNotEmpty
                            ? () {
                                Navigator.of(context).pop(); // Close drawer
                                context.read<SaleBloc>().add(StartCheckout());
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CheckoutScreen(),
                                  ),
                                );
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isBold = false, Color? color}) {
    final labelStyle = isBold
        ? AppTypography.body.copyWith(fontWeight: FontWeight.bold, color: color)
        : AppTypography.muted.copyWith(color: color);
    final valueStyle = isBold
        ? AppTypography.header.copyWith(color: color)
        : AppTypography.body.copyWith(color: color);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: labelStyle,
          ),
        ),
        Text(
          value,
          style: valueStyle,
        ),
      ],
    );
  }
}
