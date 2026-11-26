/// Receita vinda da API DummyJSON Recipes.
///
/// Todos os campos opcionais da API são validados no [Receita.fromJson]:
/// só o `id` é obrigatório (identidade estável usada em seleção e favoritos).
class Receita {
  const Receita({
    required this.id,
    required this.nome,
    this.ingredientes = const [],
    this.passos = const [],
    this.imagem,
    this.preparoMin,
    this.cozimentoMin,
    this.porcoes,
    this.avaliacao,
    this.tiposRefeicao = const [],
    this.cozinha,
    this.dificuldade,
  });

  final int id;
  final String nome;
  final List<String> ingredientes;
  final List<String> passos;
  final String? imagem;
  final num? preparoMin;
  final num? cozimentoMin;
  final int? porcoes;
  final num? avaliacao;
  final List<String> tiposRefeicao;
  final String? cozinha;
  final String? dificuldade;

  factory Receita.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw const FormatException('Receita inválida: id ausente ou não inteiro');
    }
    final porcoes = json['servings'];
    return Receita(
      id: id,
      nome: _texto(json['name']) ?? 'Receita sem nome',
      ingredientes: _listaTexto(json['ingredients']),
      passos: _listaTexto(json['instructions']),
      imagem: _texto(json['image']),
      preparoMin: _minutos(json['prepTimeMinutes']),
      cozimentoMin: _minutos(json['cookTimeMinutes']),
      porcoes: porcoes is num && porcoes > 0 ? porcoes.round() : null,
      avaliacao: json['rating'] is num ? json['rating'] as num : null,
      tiposRefeicao: _listaTexto(json['mealType']),
      cozinha: _texto(json['cuisine']),
      dificuldade: _texto(json['difficulty']),
    );
  }

  /// Total só existe quando os dois tempos são conhecidos.
  /// Ausência nunca vira zero.
  int? get totalMinutos {
    final p = preparoMin;
    final c = cozimentoMin;
    if (p == null || c == null) return null;
    return (p + c).round();
  }

  String? get avaliacaoTexto {
    final a = avaliacao;
    if (a == null) return null;
    return '${a.toStringAsFixed(1).replaceAll('.', ',')} / 5';
  }

  String? get dificuldadePt {
    final d = dificuldade;
    if (d == null) return null;
    const mapa = {'easy': 'Fácil', 'medium': 'Média', 'hard': 'Difícil'};
    return mapa[d.toLowerCase()] ?? d;
  }

  String? get cozinhaPt {
    final c = cozinha;
    if (c == null) return null;
    const mapa = {
      'italian': 'Italiana',
      'asian': 'Asiática',
      'american': 'Americana',
      'mexican': 'Mexicana',
      'brazilian': 'Brasileira',
      'japanese': 'Japonesa',
      'indian': 'Indiana',
      'thai': 'Tailandesa',
      'greek': 'Grega',
      'turkish': 'Turca',
      'lebanese': 'Libanesa',
      'moroccan': 'Marroquina',
      'korean': 'Coreana',
      'pakistani': 'Paquistanesa',
      'vietnamese': 'Vietnamita',
      'spanish': 'Espanhola',
      'french': 'Francesa',
      'russian': 'Russa',
      'mediterranean': 'Mediterrânea',
    };
    return mapa[c.toLowerCase()] ?? c;
  }

  /// Ex.: "35 min • Fácil". Partes ausentes são omitidas.
  String? get resumo {
    final partes = <String>[
      if (totalMinutos != null) '$totalMinutos min',
      if (dificuldadePt != null) dificuldadePt!,
    ];
    return partes.isEmpty ? null : partes.join(' • ');
  }

  /// Ex.: "Italiana • Fácil • 4,6 / 5".
  String get linhaDetalhe {
    final partes = <String>[
      if (cozinhaPt != null) cozinhaPt!,
      if (dificuldadePt != null) dificuldadePt!,
      if (avaliacaoTexto != null) avaliacaoTexto!,
    ];
    return partes.join(' • ');
  }

  @override
  bool operator ==(Object other) => other is Receita && other.id == id;

  @override
  int get hashCode => id.hashCode;

  static String? _texto(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  static List<String> _listaTexto(Object? v) {
    if (v is! List) return const [];
    return v
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static num? _minutos(Object? v) => v is num && v >= 0 ? v : null;
}
