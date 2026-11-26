import 'package:flutter/material.dart';

/// Barra Explorar / Favoritos compartilhada pelas telas principais.
class BarraNavegacao extends StatelessWidget {
  const BarraNavegacao({
    super.key,
    required this.indice,
    required this.aoSelecionar,
  });

  final int indice;
  final ValueChanged<int> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: indice,
      onDestinationSelected: aoSelecionar,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore),
          label: 'Explorar',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favoritos',
        ),
      ],
    );
  }
}
