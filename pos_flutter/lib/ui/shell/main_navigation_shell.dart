import 'package:flutter/material.dart';
import 'package:pos_flutter/ui/core/colors.dart';
import 'package:pos_flutter/ui/shared/widgets/cart_badge.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/sale_state.dart';
import 'package:pos_flutter/logic/sale_event.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/ui/shell/widgets/app_drawer.dart';
import 'widgets/cart_drawer.dart';

class MainNavigationShell extends StatefulWidget {
  final List<MainNavigationDestination> destinations;

  const MainNavigationShell({
    super.key,
    required this.destinations,
  });

  static _MainNavigationShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MainNavigationShellState>();
  }

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void openCart() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShiftBloc, ShiftState>(
      listener: (context, state) {
        if (state.status == ShiftStatus.open && state.currentShift != null) {
          context.read<SaleBloc>().add(UpdateShiftId(state.currentShift!.id));
        } else if (state.status == ShiftStatus.closed) {
          context.read<SaleBloc>().add(UpdateShiftId(null));
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 800;

          return Scaffold(
            key: _scaffoldKey,
            drawer: const AppDrawer(),
            endDrawer: const CartDrawer(),
            body: Row(
              children: [
                if (isDesktop && widget.destinations.length > 1)
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _onItemTapped,
                    labelType: NavigationRailLabelType.all,
                    backgroundColor: AppColors.background,
                    indicatorColor: AppColors.surface,
                    selectedIconTheme:
                        const IconThemeData(color: AppColors.textPrimary),
                    unselectedIconTheme:
                        const IconThemeData(color: AppColors.textSecondary),
                    destinations: widget.destinations
                        .map((d) => NavigationRailDestination(
                              icon: Icon(d.icon),
                              selectedIcon: Icon(d.selectedIcon ?? d.icon),
                              label: Text(d.label),
                            ))
                        .toList(),
                  ),
                if (isDesktop && widget.destinations.length > 1)
                  const VerticalDivider(width: 1),
                Expanded(
                  child: widget.destinations[_selectedIndex].screen,
                ),
              ],
            ),
            bottomNavigationBar: !isDesktop && widget.destinations.length > 1
                ? NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _onItemTapped,
                    destinations: widget.destinations
                        .map((d) => NavigationDestination(
                              icon: Icon(d.icon),
                              selectedIcon: Icon(d.selectedIcon ?? d.icon),
                              label: d.label,
                            ))
                        .toList(),
                  )
                : null,
            floatingActionButton: BlocBuilder<SaleBloc, SaleState>(
              builder: (context, state) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FloatingActionButton(
                      onPressed: openCart,
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.background,
                      child: const Icon(Icons.shopping_cart_outlined),
                    ),
                    Positioned(
                      top: -4,
                      right: -4,
                      child: CartBadge(count: state.items.length),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class MainNavigationDestination {
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final Widget screen;

  const MainNavigationDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
    required this.screen,
  });
}
