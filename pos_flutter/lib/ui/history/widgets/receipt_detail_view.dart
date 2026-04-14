import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../data/local/db.dart';
import '../../../../logic/history_bloc.dart';
import '../../../../logic/history_state.dart';
import '../../../../logic/models/payment.dart';
import '../../style/app_style.dart';

class ReceiptDetailView extends StatelessWidget {
  final String saleId;

  const ReceiptDetailView({super.key, required this.saleId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final sale = state.selectedSale;
        final items = state.selectedSaleItems;

        if (state.status == HistoryStatus.loading || sale == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
        final List<dynamic> paymentList = jsonDecode(sale.payments);
        final payments = paymentList.map((e) => Payment.fromJson(e)).toList();

        return Padding(
          padding: const EdgeInsets.all(AppStyle.spaceM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Column(
                  children: [
                    const Icon(Icons.receipt_long,
                        size: 48, color: AppStyle.primaryBlue),
                    const SizedBox(height: AppStyle.spaceS),
                    Text(
                      'Ticket #${sale.id.substring(0, 8)}',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(dateFormat.format(sale.createdAt)),
                  ],
                ),
              ),
              const Divider(height: AppStyle.spaceXL),
              const Text(
                'PRODUCTOS',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: AppStyle.spaceS),
              ...items.map((SaleItem item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${item.quantity}x ${item.productName}'),
                        ),
                        Text(
                            '\$${((item.priceCents * item.quantity) / 100).toStringAsFixed(2)}'),
                      ],
                    ),
                  )),
              const Divider(height: AppStyle.spaceXL),
              _TotalRow(
                  label: 'Subtotal',
                  value: (sale.totalCents / 1.1) / 100), // Approximate
              _TotalRow(
                  label: 'IVA (10%)',
                  value: (sale.totalCents - (sale.totalCents / 1.1)) / 100),
              _TotalRow(
                label: 'TOTAL',
                value: sale.totalCents / 100,
                isBold: true,
              ),
              const Divider(height: AppStyle.spaceXL),
              const Text(
                'MÉTODOS DE PAGO',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: AppStyle.spaceS),
              ...payments.map((p) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.method.toString().split('.').last.toUpperCase()),
                      Text('\$${(p.amountCents / 100).toStringAsFixed(2)}'),
                    ],
                  )),
              const SizedBox(height: AppStyle.spaceXL),
              SizedBox(
                width: double.infinity,
                height: AppStyle.largeTouchTarget,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reimprimiendo ticket...')),
                    );
                  },
                  icon: const Icon(Icons.print),
                  label: const Text('REIMPRIMIR TICKET'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyle.secondaryBlue,
                  ),
                ),
              ),
              const SizedBox(height: AppStyle.spaceM),
            ],
          ),
        );
      },
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;

  const _TotalRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 18 : 14,
            ),
          ),
          Text(
            '\$${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
