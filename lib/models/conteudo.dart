import 'caso.dart';

class Questao {
  const Questao({
    required this.id,
    required this.enunciado,
    required this.alternativas,
    required this.correta,
    required this.explicacao,
    this.card,
  });

  final String id;
  final String enunciado;
  final List<String> alternativas;
  final int correta;
  final String explicacao;
  final String? card;

  factory Questao.deJson(Map<String, dynamic> json) {
    return Questao(
      id: json['id'] as String,
      enunciado: json['enunciado'] as String,
      alternativas: (json['alternativas'] as List<dynamic>).cast<String>(),
      correta: json['correta'] as int,
      explicacao: json['explicacao'] as String,
      card: json['card'] as String?,
    );
  }
}

class CardResumo {
  const CardResumo({
    required this.id,
    required this.tipo,
    required this.rotulo,
    this.titulo,
    this.texto,
    this.itens = const <String>[],
  });

  final String id;
  final String tipo;
  final String rotulo;
  final String? titulo;
  final String? texto;
  final List<String> itens;

  bool get ehPegadinha => tipo == 'pegadinha';

  factory CardResumo.deJson(Map<String, dynamic> json) {
    return CardResumo(
      id: json['id'] as String? ?? 'analogia',
      tipo: json['tipo'] as String? ?? 'mecanismo',
      rotulo: json['rotulo'] as String? ?? json['tipo'] as String? ?? '',
      titulo: json['titulo'] as String?,
      texto: json['texto'] as String?,
      itens: (json['itens'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
    );
  }
}

class Gatilho {
  const Gatilho({
    required this.enunciado,
    required this.gatilho,
    required this.abre,
  });

  final String enunciado;
  final String gatilho;
  final String abre;

  factory Gatilho.deJson(Map<String, dynamic> json) {
    return Gatilho(
      enunciado: json['enunciado'] as String,
      gatilho: json['gatilho'] as String,
      abre: json['abre'] as String,
    );
  }
}

class Capitulo {
  const Capitulo({required this.segundo, required this.titulo});

  final int segundo;
  final String titulo;

  factory Capitulo.deJson(Map<String, dynamic> json) {
    return Capitulo(
      segundo: json['t'] as int,
      titulo: json['titulo'] as String,
    );
  }
}

class AulaEmVideo {
  const AulaEmVideo({
    required this.url,
    this.duracao = '',
    this.poster,
    this.capitulos = const <Capitulo>[],
  });

  final String url;
  final String duracao;
  final String? poster;
  final List<Capitulo> capitulos;

  factory AulaEmVideo.deJson(Map<String, dynamic> json) {
    return AulaEmVideo(
      url: json['url'] as String,
      duracao: json['duracao'] as String? ?? '',
      poster: json['poster'] as String?,
      capitulos: (json['capitulos'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic item) => Capitulo.deJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Tema {
  const Tema({
    required this.id,
    required this.numero,
    required this.titulo,
    required this.bloco,
    required this.peso,
    required this.aula,
    required this.cards,
    required this.gatilhos,
    required this.questoes,
    this.analogia,
    this.diagrama,
    this.video,
  });

  final String id;
  final int numero;
  final String titulo;
  final String bloco;
  final int peso;
  final String aula;
  final CardResumo? analogia;
  final String? diagrama;
  final List<CardResumo> cards;
  final List<Gatilho> gatilhos;
  final List<Questao> questoes;
  final AulaEmVideo? video;

  bool get ehGeral => bloco == 'gerais';

  factory Tema.deJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? analogia =
        json['analogia'] as Map<String, dynamic>?;
    return Tema(
      id: json['id'] as String,
      numero: json['numero'] as int,
      titulo: json['titulo'] as String,
      bloco: json['bloco'] as String,
      peso: json['peso'] as int,
      aula: json['aula'] as String? ?? '',
      analogia: analogia == null
          ? null
          : CardResumo(
              id: 'analogia',
              tipo: 'analogia',
              rotulo: 'A analogia',
              titulo: analogia['titulo'] as String?,
              texto: analogia['texto'] as String?,
            ),
      cards: (json['cards'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic item) => CardResumo.deJson(item as Map<String, dynamic>),
          )
          .toList(),
      gatilhos: (json['gatilhos'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic item) => Gatilho.deJson(item as Map<String, dynamic>))
          .toList(),
      questoes: (json['questoes'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic item) => Questao.deJson(item as Map<String, dynamic>))
          .toList(),
      diagrama: json['diagrama'] as String?,
      video: json['video'] == null
          ? null
          : AulaEmVideo.deJson(json['video'] as Map<String, dynamic>),
    );
  }
}

class Concurso {
  const Concurso({
    required this.id,
    required this.titulo,
    required this.cargo,
    required this.prova,
    required this.situacao,
    required this.formatoDaProva,
    required this.temas,
    required this.casos,
  });

  final String id;
  final String titulo;
  final String cargo;
  final DateTime prova;
  final String situacao;
  final String formatoDaProva;
  final List<Tema> temas;
  final List<Caso> casos;

  int get diasAteAProva {
    final Duration diferenca = prova.difference(DateTime.now());
    final int dias = (diferenca.inHours / 24).ceil();
    return dias < 0 ? 0 : dias;
  }

  int get totalDeQuestoes =>
      temas.fold(0, (int soma, Tema tema) => soma + tema.questoes.length);

  List<Tema> get aulasEmVideo =>
      temas.where((Tema tema) => tema.video != null).toList();

  Concurso comConteudo(List<Tema> novosTemas, List<Caso> novosCasos) =>
      Concurso(
        id: id,
        titulo: titulo,
        cargo: cargo,
        prova: prova,
        situacao: situacao,
        formatoDaProva: formatoDaProva,
        temas: novosTemas,
        casos: novosCasos,
      );

  factory Concurso.deJson(Map<String, dynamic> json) {
    return Concurso(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      cargo: json['cargo'] as String? ?? '',
      prova: DateTime.parse('${json['prova']} 13:30:00'),
      situacao: json['situacao'] as String? ?? '',
      formatoDaProva: json['prova_formato'] as String? ?? '',
      temas: const <Tema>[],
      casos: const <Caso>[],
    );
  }
}
