import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_state.dart';
import '../../widgets/charge_button.dart';
import '../../widgets/shift_status_indicator.dart';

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
      leading: const Center(child: ShiftStatusIndicator()),
      title: BlocBuilder<SaleBloc, SaleState>(
        builder: (context, state) {
          final itemCount = state.items.length;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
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
                const SizedBox(width: 8),
                // CHARGE Button
                const ChargeButton(),
              ],
            ),
          );
        },
      ),
    );
  }
}
