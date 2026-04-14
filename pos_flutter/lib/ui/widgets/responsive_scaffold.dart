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
