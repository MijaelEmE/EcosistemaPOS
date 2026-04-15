import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_event.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/core/typography.dart';
import 'package:pos_flutter/ui/shared/widgets/minimal_button.dart';

class ShiftScreen extends StatefulWidget {
  const ShiftScreen({super.key});

  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends State<ShiftScreen> {
  final _balanceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ShiftBloc>().add(LoadCurrentShift());
  }

  @override
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Caja', style: AppTypography.header),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<ShiftBloc, ShiftState>(
        listener: (context, state) {
          if (state.status == ShiftStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ShiftStatus.loading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.accent));
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatusCard(state),
                const SizedBox(height: 32),
                if (state.status == ShiftStatus.closed)
                  _buildOpenShiftForm(context),
                if (state.status == ShiftStatus.open)
                  _buildCloseShiftForm(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(ShiftState state) {
    final isOpen = state.status == ShiftStatus.open;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isOpen ? AppColors.success.withOpacity(0.1) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOpen ? AppColors.success : AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            isOpen ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
            size: 48,
            color: isOpen ? AppColors.success : AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            isOpen ? 'CAJA ABIERTA' : 'CAJA CERRADA',
            style: AppTypography.header.copyWith(
              color: isOpen ? AppColors.success : AppColors.textPrimary,
            ),
          ),
          if (isOpen && state.currentShift != null) ...[
            const SizedBox(height: 8),
            Text(
              'Desde: ${state.currentShift!.startTime.toLocal().toString().split('.')[0]}',
              style: AppTypography.muted,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOpenShiftForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Apertura de caja', style: AppTypography.header),
        const SizedBox(height: 16),
        TextField(
          controller: _balanceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Monto inicial (\$)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.attach_money),
          ),
        ),
        const SizedBox(height: 24),
        MinimalButton(
          label: 'ABRIR CAJA',
          onTap: () {
            final balance = double.tryParse(_balanceController.text) ?? 0.0;
            context.read<ShiftBloc>().add(StartShift((balance * 100).round()));
            _balanceController.clear();
          },
        ),
      ],
    );
  }

  Widget _buildCloseShiftForm(BuildContext context, ShiftState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Cierre de caja', style: AppTypography.header),
        const SizedBox(height: 16),
        TextField(
          controller: _balanceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Monto final (\$)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.attach_money),
          ),
        ),
        const SizedBox(height: 24),
        MinimalButton(
          label: 'CERRAR CAJA',
          onTap: () {
            final balance = double.tryParse(_balanceController.text) ?? 0.0;
            context.read<ShiftBloc>().add(EndShift((balance * 100).round()));
            _balanceController.clear();
          },
        ),
      ],
    );
  }
}
