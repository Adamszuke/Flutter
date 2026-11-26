import 'package:flutter/material.dart';
import 'package:projetojm/models/receita.dart';
import 'package:projetojm/state/receitas_scope.dart';
import 'package:projetojm/widgets/imagem_receita.dart';

void abrirDetalhes(BuildContext context, Receita receita) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => DetalhesPage(receita: receita)),
  );
}

/// Detalhe: reaproveita o objeto completo já recebido na listagem/pesquisa
/// (a API devolve ingredientes e instruções nesses endpoints), sem nova
/// chamada a /recipes/{id}. Decisão documentada no README.
class DetalhesPage extends StatelessWidget {
  const DetalhesPage({super.key, required this.receita});

  final Receita receita;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final controller = ReceitasScope.of(context);
    final favorita = controller.ehFavorita(receita.id);
    final linha = receita.linhaDetalhe;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receita'),
        actions: [
          IconButton(
            tooltip:
                favorita ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
            onPressed: () => controller.alternarFavorita(receita),
            icon: Icon(favorita ? Icons.favorite : Icons.favorite_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ImagemReceita(url: receita.imagem, raio: 16),
          ),
          const SizedBox(height: 16),
          Text(
            receita.nome,
            style: tema.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (linha.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(linha, style: tema.textTheme.bodyMedium),
          ],
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _tempo(context)),
              if (receita.porcoes != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _Info(
                    valor: '${receita.porcoes}',
                    rotulo: receita.porcoes == 1 ? 'porção' : 'porções',
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: _Info(
                  valor: favorita ? 'Salva' : 'Não salva',
                  rotulo: 'nos favoritos',
                  aoTocar: () => controller.alternarFavorita(receita),
                ),
              ),
            ],
          ),
          ),
          if (receita.tiposRefeicao.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final tipo in receita.tiposRefeicao)
                  Chip(label: Text(tipo)),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text('Ingredientes', style: tema.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (receita.ingredientes.isEmpty)
            const Text('Ingredientes não informados.')
          else
            for (final item in receita.ingredientes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2, right: 8),
                      child: Icon(Icons.circle, size: 8),
                    ),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          const SizedBox(height: 24),
          Text('Modo de preparo', style: tema.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (receita.passos.isEmpty)
            const Text('Modo de preparo não informado.')
          else
            for (var i = 0; i < receita.passos.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: tema.colorScheme.primaryContainer,
                      foregroundColor: tema.colorScheme.onPrimaryContainer,
                      child: Text('${i + 1}',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(receita.passos[i])),
                  ],
                ),
              ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _tempo(BuildContext context) {
    final total = receita.totalMinutos;
    if (total != null) {
      return _Info(valor: '$total min', rotulo: 'tempo total');
    }
    // Só um dos tempos é conhecido: mostra qual, sem inventar zero.
    if (receita.preparoMin != null) {
      return _Info(
        valor: '${receita.preparoMin!.round()} min',
        rotulo: 'preparo (cozimento não informado)',
      );
    }
    if (receita.cozimentoMin != null) {
      return _Info(
        valor: '${receita.cozimentoMin!.round()} min',
        rotulo: 'cozimento (preparo não informado)',
      );
    }
    return const _Info(valor: '—', rotulo: 'tempo não informado');
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.valor, required this.rotulo, this.aoTocar});

  final String valor;
  final String rotulo;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: tema.colorScheme.surfaceContainerHighest,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                valor,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                rotulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
