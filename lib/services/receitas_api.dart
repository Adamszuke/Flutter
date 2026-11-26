import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:projetojm/models/receita.dart';

enum TipoErro { rede, servidor, formato }

class ApiException implements Exception {
  const ApiException(this.tipo);

  final TipoErro tipo;

  String get mensagem => switch (tipo) {
        TipoErro.rede => 'Verifique sua conexão e tente novamente.',
        TipoErro.servidor =>
          'O servidor respondeu com erro. Tente novamente em instantes.',
        TipoErro.formato =>
          'Recebemos uma resposta inesperada. Tente novamente.',
      };
}

class ReceitasApi {
  ReceitasApi({http.Client? client}) : _client = client ?? http.Client();

  static const _host = 'dummyjson.com';

  static const limite = 30;

  final http.Client _client;

  Future<List<Receita>> listar() =>
      _buscar(Uri.https(_host, '/recipes', {'limit': '$limite'}));

  Future<List<Receita>> pesquisar(String termo) =>
      _buscar(Uri.https(_host, '/recipes/search', {'q': termo}));

  Future<List<Receita>> _buscar(Uri uri) async {
    final http.Response resposta;
    try {
      resposta = await _client.get(uri).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const ApiException(TipoErro.rede);
    }

    if (resposta.statusCode != 200) {
      throw const ApiException(TipoErro.servidor);
    }

    try {
      final corpo = utf8.decode(resposta.bodyBytes, allowMalformed: true);
      final dados = jsonDecode(corpo);
      if (dados is! Map<String, dynamic>) {
        throw const FormatException('Corpo não é um objeto');
      }
      final lista = dados['recipes'];
      if (lista is! List) {
        throw const FormatException('Campo recipes ausente');
      }
      return lista.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Receita não é um objeto');
        }
        return Receita.fromJson(item);
      }).toList();
    } on FormatException {
      throw const ApiException(TipoErro.formato);
    }
  }
}
