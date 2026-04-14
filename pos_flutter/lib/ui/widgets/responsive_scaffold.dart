import 'package:flutter/material.dart';
import 'shift_status_indicator.dart';

class NavigationDestinationData {
  final String label;
  final IconData icon;
  final Widget screen;

  const NavigationDestinationData({
    required this.label,
    required this.icon,
    required this.screen,
  });
}

class ResponsiveScaffold extends StatefulWidget {
  final List<NavigationDestinationData> destinations;

  const ResponsiveScaffold({
    super.key,
    required this.destinations,
  });

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isTablet = constraints.maxWidth >= 800;

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (int index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  indicatorColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  selectedIconTheme: IconThemeData(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  selectedLabelTextStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedIconTheme: IconThemeData(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  unselectedLabelTextStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: ShiftStatusIndicator(),
                  ),
                  labelType: NavigationRailLabelType.all,
                  destinations: widget.destinations
                      .map((d) => NavigationRailDestination(
                            icon: Icon(d.icon),
                            label: Text(d.label),
                          ))
                      .toList(),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: widget.destinations.map((d) => d.screen).toList(),
                  ),
                ),
              ],
            ),
          );
        } else {
          return Scaffold(
            body: IndexedStack(
              index: _selectedIndex,
              children: widget.destinations.map((d) => d.screen).toList(),
            ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Theme.of(context).colorScheme.surface,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor:
                  Theme.of(context).colorScheme.onSurfaceVariant,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              items: widget.destinations
                  .map((d) => BottomNavigationBarItem(
                        icon: Icon(d.icon),
                        label: d.label,
                      ))
                  .toList(),
            ),
          );
        }
      },
    );
  }
}
