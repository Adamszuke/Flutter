import 'package:flutter/material.dart';
import 'package:projetojm/screens/pesquisa_page.dart';
import 'package:projetojm/state/receitas_controller.dart';
import 'package:projetojm/state/receitas_scope.dart';
import 'package:projetojm/widgets/mensagem_estado.dart';
import 'package:projetojm/widgets/receita_card.dart';

/// Tela principal: identidade, acesso à pesquisa e listagem remota.
class ExplorarPage extends StatelessWidget {
  const ExplorarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final controller = ReceitasScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Saborê'), centerTitle: true),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Receitas',
                      style: tema.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Pesquise uma receita pelo nome.'),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    color: tema.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Buscar pelo nome',
                              style: tema.textTheme.titleMedium),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => abrirPesquisa(context),
                              icon: const Icon(Icons.search),
                              label: const Text('Buscar receitas'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Receitas disponíveis',
                      style: tema.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  const Text('Selecione uma receita para ver o preparo.'),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          ..._conteudo(controller),
        ],
      ),
    );
  }

  List<Widget> _conteudo(ReceitasController controller) {
    switch (controller.status) {
      case StatusLista.inicial:
      case StatusLista.carregando:
        return const [SliverToBoxAdapter(child: Carregando())];
      case StatusLista.erro:
        return [
          SliverToBoxAdapter(
            child: MensagemEstado(
              icone: Icons.error_outline,
              titulo: 'Não foi possível carregar as receitas.',
              mensagem: controller.erro?.mensagem,
              acoes: [
                FilledButton(
                  onPressed: controller.carregar,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ];
      case StatusLista.pronto:
        final itens = controller.receitas;
        if (itens.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: MensagemEstado(
                icone: Icons.menu_book_outlined,
                titulo: 'Nenhuma receita disponível',
                mensagem: 'A lista veio vazia. Tente carregar de novo.',
                acoes: [
                  FilledButton(
                    onPressed: controller.carregar,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList.builder(
              itemCount: itens.length,
              itemBuilder: (_, i) => ReceitaCard(receita: itens[i]),
            ),
          ),
        ];
    }
  }
}
