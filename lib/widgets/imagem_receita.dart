import 'package:flutter/material.dart';

/// Imagem de rede com alternativa visual quando ausente ou com falha.
class ImagemReceita extends StatelessWidget {
  const ImagemReceita({
    super.key,
    required this.url,
    this.largura,
    this.altura,
    this.raio = 12,
  });

  final String? url;
  final double? largura;
  final double? altura;
  final double raio;

  Widget _alternativa(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      color: cores.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant_menu, color: cores.onSurfaceVariant),
    );
  }

  @override
  Widget build(BuildContext context) {
    final endereco = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: SizedBox(
        width: largura,
        height: altura,
        child: endereco == null
            ? _alternativa(context)
            : Image.network(
                endereco,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progresso) {
                  if (progresso == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
                errorBuilder: (context, erro, pilha) => _alternativa(context),
              ),
      ),
    );
  }
}
