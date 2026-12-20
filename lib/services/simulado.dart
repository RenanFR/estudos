import 'dart:math';

import '../models/conteudo.dart';

enum TipoDeSessao { tema, prova, erros }

class ItemDeSimulado {
  const ItemDeSimulado({required this.questao, required this.tema});

  final Questao questao;
  final Tema tema;
}

class RegraDaProva {
  const RegraDaProva._();

  static const int questoesGerais = 24;
  static const int questoesEspecificas = 36;
  static const int pisoGerais = 12;
  static const int pisoEspecificas = 18;
  static const double notaMinima = 6;
  static const Duration duracao = Duration(hours: 4, minutes: 30);
}

class ErroApurado {
  const ErroApurado({required this.item, required this.marcada});

  final ItemDeSimulado item;
  final int? marcada;
}

class Apuracao {
  const Apuracao({
    required this.gerais,
    required this.geraisCertas,
    required this.especificas,
    required this.especificasCertas,
    required this.erros,
  });

  final int gerais;
  final int geraisCertas;
  final int especificas;
  final int especificasCertas;
  final List<ErroApurado> erros;

  int get pontos => geraisCertas + especificasCertas * 2;

  int get pontosPossiveis => gerais + especificas * 2;

  double get nota => pontosPossiveis == 0 ? 0 : (pontos / pontosPossiveis) * 10;

  bool get bateuPisoGerais => geraisCertas >= RegraDaProva.pisoGerais;

  bool get bateuPisoEspecificas =>
      especificasCertas >= RegraDaProva.pisoEspecificas;

  bool get aprovado =>
      bateuPisoGerais &&
      bateuPisoEspecificas &&
      nota >= RegraDaProva.notaMinima;

  List<String> get motivosDaReprovacao {
    final List<String> motivos = <String>[];
    if (!bateuPisoEspecificas) motivos.add('não bateu o piso das específicas');
    if (!bateuPisoGerais) motivos.add('não bateu o piso das gerais');
    if (nota < RegraDaProva.notaMinima) {
      motivos.add('ficou abaixo de 6,00 na média ponderada');
    }
    return motivos;
  }
}

class Simulado {
  const Simulado._();

  static final Random _sorteio = Random();

  static List<T> embaralhar<T>(List<T> lista) {
    final List<T> copia = List<T>.of(lista);
    for (int indice = copia.length - 1; indice > 0; indice--) {
      final int sorteado = _sorteio.nextInt(indice + 1);
      final T guarda = copia[indice];
      copia[indice] = copia[sorteado];
      copia[sorteado] = guarda;
    }
    return copia;
  }

  static List<ItemDeSimulado> _itensDoTema(Tema tema) => tema.questoes
      .map((Questao questao) => ItemDeSimulado(questao: questao, tema: tema))
      .toList();

  static List<ItemDeSimulado> doTema(Tema tema) =>
      embaralhar(_itensDoTema(tema));

  static List<ItemDeSimulado> _porBloco(
    List<Tema> temas,
    String bloco,
    int quantidade,
  ) {
    final List<List<ItemDeSimulado>> porTema = temas
        .where((Tema tema) => tema.bloco == bloco)
        .map((Tema tema) => embaralhar(_itensDoTema(tema)))
        .toList();

    final List<ItemDeSimulado> escolhidos = <ItemDeSimulado>[];
    int rodada = 0;
    while (escolhidos.length < quantidade) {
      bool entrouAlgum = false;
      for (final List<ItemDeSimulado> fila in porTema) {
        if (escolhidos.length >= quantidade) break;
        if (fila.length > rodada) {
          escolhidos.add(fila[rodada]);
          entrouAlgum = true;
        }
      }
      if (!entrouAlgum) break;
      rodada++;
    }
    return escolhidos;
  }

  static List<ItemDeSimulado> rodizio(List<Tema> temas, int quantidade) {
    final List<List<ItemDeSimulado>> porTema = embaralhar(
      temas.map((Tema tema) => embaralhar(_itensDoTema(tema))).toList(),
    );

    final List<ItemDeSimulado> escolhidos = <ItemDeSimulado>[];
    int rodada = 0;
    while (escolhidos.length < quantidade) {
      bool entrouAlgum = false;
      for (final List<ItemDeSimulado> fila in porTema) {
        if (escolhidos.length >= quantidade) break;
        if (fila.length > rodada) {
          escolhidos.add(fila[rodada]);
          entrouAlgum = true;
        }
      }
      if (!entrouAlgum) break;
      rodada++;
    }
    return escolhidos;
  }

  static List<ItemDeSimulado> modoProva(List<Tema> temas) {
    final List<ItemDeSimulado> especificas = _porBloco(
      temas,
      'especificas',
      RegraDaProva.questoesEspecificas,
    );
    final List<ItemDeSimulado> gerais = _porBloco(
      temas,
      'gerais',
      RegraDaProva.questoesGerais,
    );
    return <ItemDeSimulado>[...embaralhar(especificas), ...embaralhar(gerais)];
  }

  static List<ItemDeSimulado> dosErros(List<Tema> temas, List<String> ids) {
    final Map<String, ItemDeSimulado> mapa = <String, ItemDeSimulado>{};
    for (final Tema tema in temas) {
      for (final Questao questao in tema.questoes) {
        mapa[questao.id] = ItemDeSimulado(questao: questao, tema: tema);
      }
    }
    return embaralhar(
      ids.map((String id) => mapa[id]).whereType<ItemDeSimulado>().toList(),
    );
  }

  static Apuracao apurar(List<ItemDeSimulado> itens, List<int?> marcadas) {
    int gerais = 0;
    int geraisCertas = 0;
    int especificas = 0;
    int especificasCertas = 0;
    final List<ErroApurado> erros = <ErroApurado>[];

    for (int indice = 0; indice < itens.length; indice++) {
      final ItemDeSimulado item = itens[indice];
      final bool acertou = marcadas[indice] == item.questao.correta;
      if (item.tema.ehGeral) {
        gerais++;
        if (acertou) geraisCertas++;
      } else {
        especificas++;
        if (acertou) especificasCertas++;
      }
      if (!acertou) {
        erros.add(ErroApurado(item: item, marcada: marcadas[indice]));
      }
    }

    return Apuracao(
      gerais: gerais,
      geraisCertas: geraisCertas,
      especificas: especificas,
      especificasCertas: especificasCertas,
      erros: erros,
    );
  }
}
