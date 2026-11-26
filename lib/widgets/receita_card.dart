import 'package:flutter/material.dart';
import 'package:projetojm/models/receita.dart';
import 'package:projetojm/screens/detalhes_page.dart';
import 'package:projetojm/state/receitas_scope.dart';
import 'package:projetojm/widgets/imagem_receita.dart';

class ReceitaCard extends StatelessWidget {
  const ReceitaCard({super.key, required this.receita});

  final Receita receita;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final controller = ReceitasScope.of(context);
    final favorita = controller.ehFavorita(receita.id);
    final resumo = receita.resumo;
    final avaliacao = receita.avaliacaoTexto;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: () => abrirDetalhes(context, receita),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ImagemReceita(url: receita.imagem, largura: 88, altura: 88),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receita.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (resumo != null) ...[
                      const SizedBox(height: 4),
                      Text(resumo, style: tema.textTheme.bodyMedium),
                    ],
                    if (avaliacao != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(avaliacao, style: tema.textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip:
                    favorita ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                onPressed: () => controller.alternarFavorita(receita),
                icon: Icon(
                  favorita ? Icons.favorite : Icons.favorite_border,
                  color: favorita ? tema.colorScheme.primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
