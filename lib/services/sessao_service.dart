import 'dart:convert';

import 'package:flutter/foundation.dart';

class SessaoService extends ChangeNotifier {
  String? _idToken;
  String? _email;
  String? _nome;
  DateTime? _expiraEm;

  String? get idToken => _idToken;
  String? get email => _email;
  String? get nome => _nome;
  DateTime? get expiraEm => _expiraEm;

  bool get autenticado {
    final String? token = _idToken;
    final DateTime? limite = _expiraEm;
    if (token == null || limite == null) return false;
    return DateTime.now().isBefore(limite);
  }

  bool registrar(String idToken) {
    final Map<String, dynamic>? conteudo = _corpoDoToken(idToken);
    if (conteudo == null) return false;
    final int? segundosDeExpiracao = conteudo['exp'] as int?;
    if (segundosDeExpiracao == null) {
      debugPrint('O token de login veio sem prazo de validade e foi recusado.');
      return false;
    }
    _idToken = idToken;
    _email = conteudo['email'] as String?;
    _nome = conteudo['name'] as String?;
    _expiraEm = DateTime.fromMillisecondsSinceEpoch(
      segundosDeExpiracao * 1000,
    );
    debugPrint('Sessão aberta, válida até $_expiraEm.');
    notifyListeners();
    return true;
  }

  void sair() {
    _idToken = null;
    _email = null;
    _nome = null;
    _expiraEm = null;
    debugPrint('Sessão encerrada a pedido.');
    notifyListeners();
  }

  static Map<String, dynamic>? _corpoDoToken(String token) {
    final List<String> partes = token.split('.');
    if (partes.length != 3) {
      debugPrint('O token de login não tem o formato esperado.');
      return null;
    }
    try {
      final String corpo = utf8.decode(
        base64Url.decode(base64Url.normalize(partes[1])),
      );
      return jsonDecode(corpo) as Map<String, dynamic>;
    } catch (falha) {
      debugPrint('Não deu para ler o conteúdo do token de login. Motivo: $falha');
      return null;
    }
  }
}
