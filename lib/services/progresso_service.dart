import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/conteudo.dart';

class RegistroDeQuestao {
  RegistroDeQuestao({
    required this.tentativas,
    required this.acertos,
    required this.ultimoAcerto,
  });

  int tentativas;
  int acertos;
  bool ultimoAcerto;

  Map<String, dynamic> paraJson() => <String, dynamic>{
    'tentativas': tentativas,
    'acertos': acertos,
    'ultimoAcerto': ultimoAcerto,
  };

  factory RegistroDeQuestao.deJson(Map<String, dynamic> json) =>
      RegistroDeQuestao(
        tentativas: json['tentativas'] as int? ?? 0,
        acertos: json['acertos'] as int? ?? 0,
        ultimoAcerto: json['ultimoAcerto'] as bool? ?? false,
      );
}

class DesempenhoDoTema {
  const DesempenhoDoTema({
    required this.tentativas,
    required this.acertos,
    required this.respondidas,
    required this.total,
  });

  final int tentativas;
  final int acertos;
  final int respondidas;
  final int total;

  int? get percentual =>
      tentativas == 0 ? null : ((acertos / tentativas) * 100).round();
}

class ProgressoService extends ChangeNotifier {
  static const String _chave = 'estudos:progresso:v1';
  static const String _chaveRascunhos = 'estudos:rascunhos:v1';

  final Map<String, RegistroDeQuestao> _registros =
      <String, RegistroDeQuestao>{};
  final Map<String, String> _rascunhos = <String, String>{};
  SharedPreferences? _preferencias;

  Future<void> carregar() async {
    _preferencias = await SharedPreferences.getInstance();
    _carregarRascunhos();
    final String? bruto = _preferencias!.getString(_chave);
    if (bruto == null) return;
    try {
      final Map<String, dynamic> json =
          jsonDecode(bruto) as Map<String, dynamic>;
      json.forEach((String id, dynamic valor) {
        _registros[id] = RegistroDeQuestao.deJson(
          valor as Map<String, dynamic>,
        );
      });
    } catch (erro) {
      debugPrint(
        'Progresso guardado estava ilegível, começando do zero. Motivo: $erro',
      );
    }
  }

  void _carregarRascunhos() {
    final String? bruto = _preferencias?.getString(_chaveRascunhos);
    if (bruto == null) return;
    try {
      (jsonDecode(bruto) as Map<String, dynamic>).forEach(
        (String casoId, dynamic texto) => _rascunhos[casoId] = texto as String,
      );
    } catch (erro) {
      debugPrint('Rascunho guardado estava ilegível. Motivo: $erro');
    }
  }

  String rascunho(String casoId) => _rascunhos[casoId] ?? '';

  Future<void> guardarRascunho(String casoId, String texto) async {
    _rascunhos[casoId] = texto;
    await _preferencias?.setString(_chaveRascunhos, jsonEncode(_rascunhos));
  }

  Future<void> _gravar() async {
    final Map<String, dynamic> json = _registros.map(
      (String id, RegistroDeQuestao registro) =>
          MapEntry<String, dynamic>(id, registro.paraJson()),
    );
    await _preferencias?.setString(_chave, jsonEncode(json));
  }

  void registrarResposta(String questaoId, {required bool acertou}) {
    final RegistroDeQuestao registro = _registros.putIfAbsent(
      questaoId,
      () => RegistroDeQuestao(tentativas: 0, acertos: 0, ultimoAcerto: false),
    );
    registro.tentativas += 1;
    if (acertou) registro.acertos += 1;
    registro.ultimoAcerto = acertou;
    _gravar();
    notifyListeners();
  }

  RegistroDeQuestao? registro(String questaoId) => _registros[questaoId];

  DesempenhoDoTema desempenhoDoTema(Tema tema) {
    int tentativas = 0;
    int acertos = 0;
    int respondidas = 0;
    for (final Questao questao in tema.questoes) {
      final RegistroDeQuestao? registro = _registros[questao.id];
      if (registro == null) continue;
      tentativas += registro.tentativas;
      acertos += registro.acertos;
      respondidas += 1;
    }
    return DesempenhoDoTema(
      tentativas: tentativas,
      acertos: acertos,
      respondidas: respondidas,
      total: tema.questoes.length,
    );
  }

  int get totalDeTentativas => _registros.values.fold(
    0,
    (int soma, RegistroDeQuestao item) => soma + item.tentativas,
  );

  int get totalDeAcertos => _registros.values.fold(
    0,
    (int soma, RegistroDeQuestao item) => soma + item.acertos,
  );

  int? get percentualGeral => totalDeTentativas == 0
      ? null
      : ((totalDeAcertos / totalDeTentativas) * 100).round();

  List<String> get idsEmAberto => _registros.entries
      .where(
        (MapEntry<String, RegistroDeQuestao> entrada) =>
            !entrada.value.ultimoAcerto,
      )
      .map((MapEntry<String, RegistroDeQuestao> entrada) => entrada.key)
      .toList();

  Future<void> limpar() async {
    _registros.clear();
    _rascunhos.clear();
    await _preferencias?.remove(_chave);
    await _preferencias?.remove(_chaveRascunhos);
    notifyListeners();
  }
}
