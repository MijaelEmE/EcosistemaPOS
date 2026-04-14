import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_state.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/shift_bloc.dart';
import '../../../logic/shift_state.dart';
import '../../history/history_screen.dart';
import '../../shift/shift_management_screen.dart';
import '../../style/app_style.dart';

class MobileHeader extends StatelessWidget implements PreferredSizeWidget {
  const MobileHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 1,
      backgroundColor: Colors.white,
      titleSpacing: 0,
      leading: BlocBuilder<ShiftBloc, ShiftState>(
        builder: (context, state) {
          final bool isOpen = state.isOpen;
          return IconButton(
            icon: Icon(
              Icons.point_of_sale,
              color: isOpen ? AppStyle.successGreen : AppStyle.dangerRed,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const ShiftManagementScreen()),
              );
            },
          );
        },
      ),
      title: BlocBuilder<SaleBloc, SaleState>(
        builder: (context, state) {
          final itemCount = state.items.length;
          final total = state.totalCents / 100.0;

          return Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: Row(
              children: [
                // Ticket Badge/Button
                Flexible(
                  child: InkWell(
                    onTap: () {
                      // Logic to toggle TicketOverlay (Phase 4)
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shopping_cart_outlined,
                            color: Colors.black, size: 20),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Ticket ($itemCount)',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // CHARGE Button
                ElevatedButton(
                  onPressed: state.items.isEmpty
                      ? null
                      : () {
                          context.read<SaleBloc>().add(StartCheckout());
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyle.successGreen,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'COBRAR \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.history, color: Colors.black),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            );
          },
        ),
      ],
    );
  }
}
