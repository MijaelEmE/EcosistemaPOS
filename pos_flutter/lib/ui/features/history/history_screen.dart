import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/logic/history_bloc.dart';
import 'package:pos_flutter/logic/history_event.dart';
import 'package:pos_flutter/logic/history_state.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/search_field.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(LoadHistory());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Historial', style: AppTypography.header),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchField(
              hintText: 'Buscar ventas...',
              onChanged: (query) {
                context.read<HistoryBloc>().add(SearchHistory(query));
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                if (state.status == HistoryStatus.loading &&
                    state.sales.isEmpty) {
                  return const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.accent));
                }

                if (state.sales.isEmpty) {
                  return Center(
                    child: Text(
                      'No hay ventas registradas',
                      style: AppTypography.body
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.sales.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sale = state.sales[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      title: Text(
                        'Venta #${sale.id.substring(0, 8)}',
                        style: AppTypography.body
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${sale.createdAt.toLocal().toString().split('.')[0]}',
                        style: AppTypography.muted,
                      ),
                      trailing: Text(
                        '\$${(sale.totalCents / 100).toStringAsFixed(2)}',
                        style: AppTypography.body
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        // Show details dialog or screen
                        _showSaleDetails(context, sale.id);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showSaleDetails(BuildContext context, String saleId) {
    context.read<HistoryBloc>().add(SelectSale(saleId));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: BlocBuilder<HistoryBloc, HistoryState>(
            builder: (context, state) {
              if (state.status == HistoryStatus.loading) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent));
              }

              if (state.selectedSale == null) return const SizedBox.shrink();

              final sale = state.selectedSale!;
              return ListView(
                controller: scrollController,
                children: [
                  Text('Detalle de Venta', style: AppTypography.header),
                  const SizedBox(height: 16),
                  Text('ID: ${sale.id}', style: AppTypography.muted),
                  const Divider(height: 32),
                  ...state.selectedSaleItems
                      .map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.quantity}x ${item.productName}'),
                                Text(
                                    '\$${(item.priceCents * item.quantity / 100).toStringAsFixed(2)}'),
                              ],
                            ),
                          ))
                      .toList(),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TOTAL',
                          style: AppTypography.body
                              .copyWith(fontWeight: FontWeight.bold)),
                      Text(
                        '\$${(sale.totalCents / 100).toStringAsFixed(2)}',
                        style: AppTypography.header
                            .copyWith(color: AppColors.accent),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
