import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/sale_bloc.dart';
import '../../../logic/sale_event.dart';
import '../../../logic/sale_state.dart';
import '../../style/app_style.dart';

class CustomerSelector extends StatelessWidget {
  const CustomerSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaleBloc, SaleState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppStyle.spaceM, vertical: AppStyle.spaceS),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.person_outline, color: AppStyle.primaryBlue),
              const SizedBox(width: AppStyle.spaceS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Cliente",
                      style: TextStyle(fontSize: 12, color: AppStyle.textMuted),
                    ),
                    Text(
                      state.customerId ?? "Consumidor Final",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              ),
              if (state.customerId != null)
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    context.read<SaleBloc>().add(SetCustomer(null));
                  },
                )
              else
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppStyle.primaryBlue),
                  onPressed: () {
                    _showCustomerInputDialog(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showCustomerInputDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Seleccionar Cliente"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: "Nombre o ID del Cliente",
            hintText: "Ej: Juan Perez",
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCELAR"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<SaleBloc>().add(SetCustomer(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text("SELECCIONAR"),
          ),
        ],
      ),
    );
  }
}
