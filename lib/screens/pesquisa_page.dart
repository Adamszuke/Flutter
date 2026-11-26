import 'package:flutter/material.dart';
import 'package:projetojm/models/receita.dart';
import 'package:projetojm/services/receitas_api.dart';
import 'package:projetojm/state/receitas_scope.dart';
import 'package:projetojm/widgets/barra_navegacao.dart';
import 'package:projetojm/widgets/mensagem_estado.dart';
import 'package:projetojm/widgets/receita_card.dart';

void abrirPesquisa(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PesquisaPage()),
  );
}

enum _Fase { inicial, carregando, resultados, vazio, erro }

/// Pesquisa remota por nome. A página fica na pilha ao abrir um detalhe,
/// então voltar mantém termo e resultados (RF09).
class PesquisaPage extends StatefulWidget {
  const PesquisaPage({super.key});

  @override
  State<PesquisaPage> createState() => _PesquisaPageState();
}

class _PesquisaPageState extends State<PesquisaPage> {
  final _campo = TextEditingController();
  final _foco = FocusNode();

  _Fase _fase = _Fase.inicial;
  String? _erroCampo;
  String _termo = '';
  List<Receita> _resultados = const [];
  ApiException? _erro;

  // Identifica a consulta válida. Resposta de consulta antiga é descartada.
  int _consulta = 0;

  @override
  void dispose() {
    _campo.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _pesquisar([String? termoForcado]) async {
    if (_fase == _Fase.carregando) return; // evita cliques repetidos

    final termo = (termoForcado ?? _campo.text).trim();
    if (termo.isEmpty) {
      setState(() => _erroCampo = 'Digite um nome para pesquisar.');
      return;
    }

    FocusScope.of(context).unfocus();
    final api = ReceitasScope.read(context).api;
    final minha = ++_consulta;
    setState(() {
      _erroCampo = null;
      _termo = termo;
      _fase = _Fase.carregando;
    });

    try {
      final lista = await api.pesquisar(termo);
      if (!mounted || minha != _consulta) return;
      setState(() {
        _resultados = lista;
        _fase = lista.isEmpty ? _Fase.vazio : _Fase.resultados;
      });
    } on ApiException catch (e) {
      if (!mounted || minha != _consulta) return;
      setState(() {
        _erro = e;
        _fase = _Fase.erro;
      });
    }
  }

  void _limpar() {
    _consulta++; // invalida qualquer consulta em andamento
    _campo.clear();
    setState(() {
      _termo = '';
      _resultados = const [];
      _erroCampo = null;
      _fase = _Fase.inicial;
    });
  }

  void _alterar() {
    _campo.selection =
        TextSelection(baseOffset: 0, extentOffset: _campo.text.length);
    _foco.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final carregando = _fase == _Fase.carregando;

    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar receitas')),
      bottomNavigationBar: BarraNavegacao(
        indice: 0,
        aoSelecionar: (i) {
          ReceitasScope.read(context).irParaAba(i);
          Navigator.of(context).popUntil((rota) => rota.isFirst);
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_fase == _Fase.inicial) ...[
            Text('Qual receita você procura?',
                style: tema.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _campo,
            focusNode: _foco,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _pesquisar(),
            onChanged: (_) {
              if (_erroCampo != null) setState(() => _erroCampo = null);
            },
            decoration: InputDecoration(
              labelText: 'Nome da receita',
              helperText: 'Buscar pelo nome',
              errorText: _erroCampo,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: carregando ? null : _pesquisar,
            child: carregando
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Pesquisar'),
          ),
          const SizedBox(height: 16),
          ..._corpo(tema),
        ],
      ),
    );
  }

  List<Widget> _corpo(ThemeData tema) {
    switch (_fase) {
      case _Fase.inicial:
        return const [Text('Você pode buscar por parte do nome da receita.')];
      case _Fase.carregando:
        return const [Carregando(texto: 'Pesquisando…')];
      case _Fase.erro:
        return [
          MensagemEstado(
            icone: Icons.error_outline,
            titulo: 'Não foi possível pesquisar.',
            mensagem: _erro?.mensagem,
            acoes: [
              FilledButton(
                onPressed: () => _pesquisar(_termo),
                child: const Text('Tentar novamente'),
              ),
              OutlinedButton(
                onPressed: _limpar,
                child: const Text('Limpar pesquisa'),
              ),
            ],
          ),
        ];
      case _Fase.vazio:
        return [
          MensagemEstado(
            icone: Icons.search_off,
            titulo: 'Nenhum resultado',
            mensagem: 'Não encontramos receitas para esse nome.\nTente outro termo.',
            acoes: [
              FilledButton(
                onPressed: _alterar,
                child: const Text('Alterar pesquisa'),
              ),
              OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Ver todas as receitas'),
              ),
            ],
          ),
        ];
      case _Fase.resultados:
        return [
          Text('Resultados para “$_termo”', style: tema.textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text('Toque na receita para ver o preparo.'),
          const SizedBox(height: 8),
          for (final r in _resultados) ReceitaCard(receita: r),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _limpar,
            icon: const Icon(Icons.clear),
            label: const Text('Limpar pesquisa'),
          ),
        ];
    }
  }
}
