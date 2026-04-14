import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../logic/history_bloc.dart';
import '../../../logic/history_event.dart';
import '../../../logic/history_state.dart';
import '../../../data/local/db.dart';
import '../style/app_style.dart';
import 'widgets/receipt_detail_view.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Ventas'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.all(AppStyle.spaceS),
            child: TextField(
              onChanged: (value) {
                context.read<HistoryBloc>().add(SearchHistory(value));
              },
              decoration: InputDecoration(
                hintText: 'Buscar por ID o Cliente...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppStyle.minTouchTarget / 4),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<HistoryBloc, HistoryState>(
        builder: (context, state) {
          if (state.status == HistoryStatus.loading && state.sales.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.sales.isEmpty) {
            return const Center(
              child: Text('No se encontraron ventas.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppStyle.spaceS),
            itemCount: state.sales.length,
            itemBuilder: (context, index) {
              final sale = state.sales[index];
              return _SaleTile(sale: sale);
            },
          );
        },
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  final Sale sale;

  const _SaleTile({required this.sale});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: AppStyle.spaceS),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppStyle.spaceM,
          vertical: AppStyle.spaceS,
        ),
        onTap: () {
          context.read<HistoryBloc>().add(SelectSale(sale.id));
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (context) => ReceiptDetailView(saleId: sale.id),
          );
        },
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ticket #${sale.id.substring(0, 8)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '\$${(sale.totalCents / 100).toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppStyle.primaryBlue,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(dateFormat.format(sale.createdAt)),
            if (sale.customerId != null) ...[
              const SizedBox(height: 2),
              Text('Cliente: ${sale.customerId}'),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
