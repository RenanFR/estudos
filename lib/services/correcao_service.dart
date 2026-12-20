import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/caso.dart';
import 'configuracao_service.dart';

class FalhaDeCorrecao implements Exception {
  const FalhaDeCorrecao(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

class CorrecaoService {
  CorrecaoService(this._configuracao, {http.Client? cliente})
    : _cliente = cliente ?? http.Client();

  final ConfiguracaoService _configuracao;
  final http.Client _cliente;

  Future<CorrecaoDoCaso> corrigir({
    required Caso caso,
    required String texto,
  }) async {
    if (!_configuracao.configurado) {
      throw const FalhaDeCorrecao(
        'Falta configurar o endereço e a senha da correção.',
      );
    }
    if (texto.trim().length < 200) {
      throw const FalhaDeCorrecao(
        'Texto curto demais para ser corrigido como estudo de caso.',
      );
    }

    final Uri endereco = Uri.parse('${_configuracao.endereco}/corrigir');
    final http.Response resposta = await _cliente
        .post(
          endereco,
          headers: <String, String>{
            'content-type': 'application/json',
            'x-senha': _configuracao.senha,
          },
          body: jsonEncode(<String, dynamic>{
            'titulo': caso.titulo,
            'comando': caso.comando,
            'linhasMaximas': caso.linhasMaximas,
            'linhasEstimadas': RegraDoEstudoDeCaso.linhasDe(texto),
            'espelho': caso.espelho
                .map(
                  (ItemDeEspelho item) => <String, dynamic>{
                    'id': item.id,
                    'peso': item.peso,
                    'ponto': item.ponto,
                  },
                )
                .toList(),
            'texto': texto,
          }),
        )
        .timeout(const Duration(minutes: 3));

    if (resposta.statusCode == 401) {
      throw const FalhaDeCorrecao('Senha da correção recusada.');
    }
    if (resposta.statusCode != 200) {
      throw FalhaDeCorrecao(
        'A correção respondeu ${resposta.statusCode}. Tente de novo em alguns minutos.',
      );
    }

    final Map<String, dynamic> corpo =
        jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
    return CorrecaoDoCaso.deJson(caso.id, corpo);
  }

  Future<List<int>> gerarAudio({
    required String roteiro,
    required String voz,
  }) async {
    if (!_configuracao.configurado) {
      throw const FalhaDeCorrecao(
        'Falta configurar o endereço e a senha da correção.',
      );
    }

    final Uri endereco = Uri.parse('${_configuracao.endereco}/gota');
    final http.Response resposta = await _cliente
        .post(
          endereco,
          headers: <String, String>{
            'content-type': 'application/json',
            'x-senha': _configuracao.senha,
          },
          body: jsonEncode(<String, dynamic>{'roteiro': roteiro, 'voz': voz}),
        )
        .timeout(const Duration(minutes: 10));

    if (resposta.statusCode == 401) {
      throw const FalhaDeCorrecao('Senha da correção recusada.');
    }
    if (resposta.statusCode != 200) {
      throw FalhaDeCorrecao(
        'A geração do áudio respondeu ${resposta.statusCode}.',
      );
    }
    return resposta.bodyBytes;
  }
}
