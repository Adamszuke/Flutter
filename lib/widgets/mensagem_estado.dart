import 'package:flutter/material.dart';

/// Bloco centralizado para estados: erro, vazio, carregando.
class MensagemEstado extends StatelessWidget {
  const MensagemEstado({
    super.key,
    required this.icone,
    required this.titulo,
    this.mensagem,
    this.acoes = const [],
  });

  final IconData icone;
  final String titulo;
  final String? mensagem;
  final List<Widget> acoes;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 48, color: tema.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge,
            ),
            if (mensagem != null) ...[
              const SizedBox(height: 8),
              Text(
                mensagem!,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium,
              ),
            ],
            if (acoes.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: acoes,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class Carregando extends StatelessWidget {
  const Carregando({super.key, this.texto = 'Carregando receitas…'});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(texto),
          ],
        ),
      ),
    );
  }
}
