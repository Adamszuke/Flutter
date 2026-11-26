import 'package:flutter/material.dart';
import 'package:projetojm/state/receitas_scope.dart';
import 'package:projetojm/widgets/mensagem_estado.dart';
import 'package:projetojm/widgets/receita_card.dart';

class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final controller = ReceitasScope.of(context);
    final itens = controller.favoritos;

    return Scaffold(
      appBar: AppBar(title: const Text('Saborê'), centerTitle: true),
      body: itens.isEmpty
          ? MensagemEstado(
              icone: Icons.favorite_border,
              titulo: 'Nenhum favorito',
              mensagem: 'Marque uma receita como favorita para encontrá-la aqui.',
              acoes: [
                FilledButton(
                  onPressed: () => controller.irParaAba(0),
                  child: const Text('Explorar receitas'),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Favoritos',
                    style: tema.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Receitas salvas nesta sessão.'),
                const SizedBox(height: 8),
                for (final r in itens) ReceitaCard(receita: r),
                const SizedBox(height: 8),
                const Text('Toque no coração para remover.'),
              ],
            ),
    );
  }
}
