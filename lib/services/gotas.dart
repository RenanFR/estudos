import '../models/conteudo.dart';
import 'progresso_service.dart';

enum JanelaDeEstudo { caminhada, academia }

extension DadosDaJanela on JanelaDeEstudo {
  String get titulo => switch (this) {
    JanelaDeEstudo.caminhada => 'Caminhada com o cachorro',
    JanelaDeEstudo.academia => 'Treino na academia',
  };

  Duration get duracao => switch (this) {
    JanelaDeEstudo.caminhada => const Duration(minutes: 30),
    JanelaDeEstudo.academia => const Duration(hours: 1),
  };

  int get caracteres => duracao.inMinutes * Gotas.caracteresPorMinuto;
}

class Faixa {
  const Faixa({
    required this.numero,
    required this.titulo,
    required this.texto,
  });

  final int numero;
  final String titulo;
  final String texto;

  Duration get duracaoEstimada => Duration(
    seconds: (texto.length / Gotas.caracteresPorMinuto * 60).round(),
  );
}

class Gota {
  const Gota({
    required this.janela,
    required this.faixas,
    required this.temasCobertos,
    required this.questoesEmAberto,
  });

  final JanelaDeEstudo janela;
  final List<Faixa> faixas;
  final List<String> temasCobertos;
  final int questoesEmAberto;

  int get caracteres =>
      faixas.fold(0, (int soma, Faixa faixa) => soma + faixa.texto.length);

  Duration get duracaoEstimada =>
      Duration(seconds: (caracteres / Gotas.caracteresPorMinuto * 60).round());

  double get custoEstimadoEmDolares => caracteres / 1000000 * 15;
}

class Gotas {
  const Gotas._();

  static const int caracteresPorMinuto = 1000;
  static const int caracteresPorFaixa = 3600;

  static Gota montar({
    required JanelaDeEstudo janela,
    required List<Tema> temas,
    required ProgressoService progresso,
  }) {
    final List<String> emAberto = progresso.idsEmAberto;
    final Set<String> idsEmAberto = emAberto.toSet();

    final List<Tema> ordenados = List<Tema>.of(temas)
      ..sort((Tema um, Tema outro) {
        final int dele = _prioridade(um, progresso, idsEmAberto);
        final int dooutro = _prioridade(outro, progresso, idsEmAberto);
        if (dele != dooutro) return dooutro.compareTo(dele);
        return um.numero.compareTo(outro.numero);
      });

    final StringBuffer roteiro = StringBuffer();
    final List<String> cobertos = <String>[];
    final int alvo = janela.caracteres;

    roteiro.writeln(_abertura(janela, emAberto.length));

    for (final Tema tema in ordenados) {
      if (roteiro.length >= alvo) break;
      final String bloco = _blocoDoTema(tema, progresso, idsEmAberto);
      if (bloco.trim().isEmpty) continue;
      roteiro.writeln(bloco);
      cobertos.add(tema.titulo);
    }

    roteiro.writeln(_fecho());

    return Gota(
      janela: janela,
      faixas: _fatiar(roteiro.toString(), alvo),
      temasCobertos: cobertos,
      questoesEmAberto: emAberto.length,
    );
  }

  static int _prioridade(
    Tema tema,
    ProgressoService progresso,
    Set<String> emAberto,
  ) {
    final int erradas = tema.questoes
        .where((Questao questao) => emAberto.contains(questao.id))
        .length;
    final DesempenhoDoTema desempenho = progresso.desempenhoDoTema(tema);
    final int aproveitamento = desempenho.percentual ?? -1;
    final int pesoDoBloco = tema.ehGeral ? 1 : 2;
    if (erradas > 0) return 1000 + erradas * 10 * pesoDoBloco;
    if (aproveitamento < 0) return 400 * pesoDoBloco;
    return (100 - aproveitamento) * pesoDoBloco;
  }

  static String _abertura(JanelaDeEstudo janela, int emAberto) {
    final String tempo = janela.duracao.inMinutes >= 60
        ? 'uma hora'
        : '${janela.duracao.inMinutes} minutos';
    final String situacao = emAberto == 0
        ? 'Como você não tem erro em aberto, esta gota passa pelos temas que você menos treinou.'
        : emAberto == 1
        ? 'Esta gota foi montada a partir da única questão que você errou na última tentativa.'
        : 'Esta gota foi montada a partir das $emAberto questões que você errou na última tentativa.';
    return 'Gota de revisão para $tempo. $situacao '
        'Ouça sem anotar. Quando eu fizer uma pergunta, responda em voz alta antes da resposta chegar. '
        'Pronto. Vamos começar.\n';
  }

  static String _blocoDoTema(
    Tema tema,
    ProgressoService progresso,
    Set<String> emAberto,
  ) {
    final StringBuffer bloco = StringBuffer();
    bloco.writeln('\nTema: ${tema.titulo}.');
    final CardResumo? analogia = tema.analogia;
    if (analogia != null) {
      bloco.writeln(
        '${analogia.titulo ?? ''} ${_falavel(analogia.texto ?? '')}',
      );
    }

    final List<Questao> erradas = tema.questoes
        .where((Questao questao) => emAberto.contains(questao.id))
        .toList();
    final List<Questao> escolhidas = erradas.isNotEmpty
        ? erradas
        : tema.questoes.take(3).toList();

    for (final Questao questao in escolhidas.take(5)) {
      final String correta = questao.alternativas[questao.correta];
      bloco.writeln('\nPergunta. ${_falavel(questao.enunciado)}');
      bloco.writeln('Pense. ... ... ... ...');
      bloco.writeln('A resposta é: $correta');
      bloco.writeln(_falavel(questao.explicacao));
    }

    if (tema.gatilhos.isNotEmpty) {
      bloco.writeln('\nGatilhos de enunciado deste tema.');
      for (final Gatilho gatilho in tema.gatilhos.take(5)) {
        bloco.writeln(
          'Se o enunciado disser ${_falavel(gatilho.enunciado)}, '
          'isso abre: ${_falavel(gatilho.abre)}',
        );
      }
    }

    return bloco.toString();
  }

  static String _fecho() =>
      '\nFim da gota. O que você respondeu em voz alta e errou é o que vale repetir hoje à noite, '
      'no modo refazer os erros.';

  static String _falavel(String texto) => texto
      .replaceAll('**', '')
      .replaceAll('"', '')
      .replaceAll('·', ',')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static List<Faixa> _fatiar(String roteiro, int alvo) {
    final String completo = roteiro.length > alvo
        ? roteiro.substring(0, alvo)
        : roteiro;
    final List<String> paragrafos = completo.split('\n');
    final List<Faixa> faixas = <Faixa>[];
    final StringBuffer atual = StringBuffer();

    void fechar() {
      final String texto = atual.toString().trim();
      if (texto.isEmpty) return;
      faixas.add(
        Faixa(
          numero: faixas.length + 1,
          titulo: 'Faixa ${faixas.length + 1}',
          texto: texto,
        ),
      );
      atual.clear();
    }

    for (final String paragrafo in paragrafos) {
      if (atual.length + paragrafo.length + 1 > caracteresPorFaixa) fechar();
      atual.writeln(paragrafo);
    }
    fechar();
    return faixas;
  }
}
