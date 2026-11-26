import 'package:flutter/material.dart';
import 'package:projetojm/screens/explorar_page.dart';
import 'package:projetojm/screens/favoritos_page.dart';
import 'package:projetojm/state/receitas_scope.dart';
import 'package:projetojm/widgets/barra_navegacao.dart';

/// Casca com as abas Explorar e Favoritos. IndexedStack preserva a rolagem.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  void initState() {
    super.initState();
    // Uma única vez, após o primeiro frame. build() nunca dispara requisição.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ReceitasScope.read(context).iniciar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ReceitasScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: controller.aba,
        children: const [ExplorarPage(), FavoritosPage()],
      ),
      bottomNavigationBar: BarraNavegacao(
        indice: controller.aba,
        aoSelecionar: controller.irParaAba,
      ),
    );
  }
}
