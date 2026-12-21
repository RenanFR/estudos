import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/modulo.dart';

class FalhaDeAcesso implements Exception {
  const FalhaDeAcesso(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

class ModulosService {
  static const String enderecoDoAcervo = String.fromEnvironment(
    'MODULOS_URL',
    defaultValue:
        'https://9x82m589g9.execute-api.us-east-1.amazonaws.com/modulos',
  );

  static const String clientIdDoGoogle = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue:
        '843622435822-jut9q254am4nom5io1uphmd5m890nuh2.apps.googleusercontent.com',
  );

  Future<ConteudoDeModulo> buscarRestrito({
    required String chave,
    required String idToken,
  }) async {
    final Uri endereco = Uri.parse('$enderecoDoAcervo/$chave');
    http.Response resposta;
    try {
      resposta = await http.get(
        endereco,
        headers: <String, String>{'Authorization': 'Bearer $idToken'},
      );
    } catch (falha) {
      debugPrint('Falha ao falar com o acervo de módulos. Motivo: $falha');
      throw const FalhaDeAcesso(
        'Não deu para falar com o acervo agora. Confira a conexão e tente de novo.',
      );
    }

    if (resposta.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
      debugPrint('Módulo [$chave] recebido do acervo.');
      return ConteudoDeModulo.deJson(json);
    }

    debugPrint(
      'O acervo recusou o módulo [$chave] com código ${resposta.statusCode}.',
    );
    throw FalhaDeAcesso(_motivo(resposta));
  }

  Future<ConteudoDeModulo> buscarPublico(String arquivo) async {
    final Map<String, dynamic> json =
        jsonDecode(
              await rootBundle.loadString('assets/data/trabalho/$arquivo'),
            )
            as Map<String, dynamic>;
    return ConteudoDeModulo.deJson(json);
  }

  static String _motivo(http.Response resposta) {
    switch (resposta.statusCode) {
      case 401:
        return 'A entrada expirou. Entre com o Google de novo.';
      case 403:
        return 'Esta conta não tem acesso aos módulos restritos.';
      case 404:
        return 'Este módulo ainda não foi publicado no acervo.';
      default:
        return 'O acervo respondeu com erro ${resposta.statusCode}.';
    }
  }
}
