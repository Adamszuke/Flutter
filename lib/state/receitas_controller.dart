import 'package:flutter/widgets.dart';
import 'package:projetojm/models/receita.dart';
import 'package:projetojm/services/receitas_api.dart';

enum StatusLista { inicial, carregando, pronto, erro }

/// Única fonte de verdade: listagem, estado de carregamento, favoritos
/// e aba atual. As telas apenas leem e chamam métodos daqui.
class ReceitasController extends ChangeNotifier {
  ReceitasController({ReceitasApi? api}) : api = api ?? ReceitasApi();

  final ReceitasApi api;

  StatusLista _status = StatusLista.inicial;
  List<Receita> _receitas = const [];
  ApiException? _erro;
  int _aba = 0;

  // Mapa por id: impede duplicatas e preserva ordem de inserção.
  final Map<int, Receita> _favoritos = {};

  StatusLista get status => _status;
  List<Receita> get receitas => _receitas;
  ApiException? get erro => _erro;
  int get aba => _aba;
  List<Receita> get favoritos => _favoritos.values.toList();

  bool ehFavorita(int id) => _favoritos.containsKey(id);

  void alternarFavorita(Receita receita) {
    if (_favoritos.containsKey(receita.id)) {
      _favoritos.remove(receita.id);
    } else {
      _favoritos[receita.id] = receita;
    }
    notifyListeners();
  }

  void irParaAba(int indice) {
    if (_aba == indice) return;
    _aba = indice;
    notifyListeners();
  }

  /// Chamado uma vez na abertura. Chamadas repetidas são ignoradas.
  void iniciar() {
    if (_status == StatusLista.inicial) carregar();
  }

  /// Ignora chamada enquanto outra está em andamento (evita cliques repetidos).
  Future<void> carregar() async {
    if (_status == StatusLista.carregando) return;
    _status = StatusLista.carregando;
    _erro = null;
    notifyListeners();
    try {
      _receitas = await api.listar();
      _status = StatusLista.pronto;
    } on ApiException catch (e) {
      _erro = e;
      _status = StatusLista.erro;
    }
    notifyListeners();
  }
}
