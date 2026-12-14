import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // Keine schwebenden Buttons: Sie würden Listeninhalte verdecken. Aktionen stehen im Kopf der Bildschirme.
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Übersicht',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Vorsorge',
          ),
          NavigationDestination(icon: Icon(Icons.show_chart_rounded), label: 'Wachstum'),
          NavigationDestination(icon: Icon(Icons.menu_rounded), label: 'Mehr'),
        ],
      ),
    );
  }
}
