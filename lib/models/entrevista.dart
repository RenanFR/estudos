import 'conteudo.dart';

class BlocoDeHistoria {
  const BlocoDeHistoria({
    required this.rotulo,
    this.tipo,
    this.texto,
    this.itens = const <String>[],
  });

  final String rotulo;
  final String? tipo;
  final String? texto;
  final List<String> itens;

  bool get ehPegadinha => tipo == 'pegadinha';

  factory BlocoDeHistoria.deJson(Map<String, dynamic> json) {
    return BlocoDeHistoria(
      rotulo: json['rotulo'] as String? ?? '',
      tipo: json['tipo'] as String?,
      texto: json['texto'] as String?,
      itens: (json['itens'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
    );
  }
}

class Historia {
  const Historia({
    required this.id,
    required this.titulo,
    required this.responde,
    required this.blocos,
    this.tese,
    this.fecho,
  });

  final String id;
  final String titulo;
  final String responde;
  final String? tese;
  final List<BlocoDeHistoria> blocos;
  final String? fecho;

  factory Historia.deJson(Map<String, dynamic> json) {
    return Historia(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      responde: json['responde'] as String? ?? '',
      tese: json['tese'] as String?,
      fecho: json['fecho'] as String?,
      blocos: (json['blocos'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic item) =>
                BlocoDeHistoria.deJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class PerguntaDeEntrevista {
  const PerguntaDeEntrevista({
    required this.id,
    required this.tipo,
    required this.pergunta,
    required this.pontos,
    this.fonte,
    this.armadilha,
    this.historia,
  });

  final String id;
  final String tipo;
  final String pergunta;
  final List<String> pontos;
  final String? fonte;
  final String? armadilha;
  final String? historia;

  factory PerguntaDeEntrevista.deJson(Map<String, dynamic> json) {
    return PerguntaDeEntrevista(
      id: json['id'] as String,
      tipo: json['tipo'] as String? ?? '',
      pergunta: json['pergunta'] as String,
      pontos: (json['pontos'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
      fonte: json['fonte'] as String?,
      armadilha: json['armadilha'] as String?,
      historia: json['historia'] as String?,
    );
  }
}

class Abertura {
  const Abertura({required this.nota, required this.texto});

  final String nota;
  final String texto;
}

class Entrevista {
  const Entrevista({
    required this.id,
    required this.empresa,
    required this.vaga,
    required this.etapa,
    required this.quando,
    required this.situacao,
    required this.objetivo,
    required this.contexto,
    required this.historias,
    required this.perguntas,
    required this.minhasPerguntas,
    required this.armadilhas,
    required this.depois,
    required this.temas,
    this.data,
    this.abertura,
    this.aula,
  });

  final String id;
  final String empresa;
  final String vaga;
  final String etapa;
  final String quando;
  final String situacao;
  final String objetivo;
  final DateTime? data;
  final Abertura? abertura;
  final List<CardResumo> contexto;
  final List<Historia> historias;
  final List<PerguntaDeEntrevista> perguntas;
  final List<String> minhasPerguntas;
  final List<String> armadilhas;
  final List<String> depois;
  final List<Tema> temas;
  final AulaEmVideo? aula;

  Entrevista comTemas(List<Tema> novosTemas) => Entrevista(
    id: id,
    empresa: empresa,
    vaga: vaga,
    etapa: etapa,
    quando: quando,
    situacao: situacao,
    objetivo: objetivo,
    data: data,
    abertura: abertura,
    aula: aula,
    contexto: contexto,
    historias: historias,
    perguntas: perguntas,
    minhasPerguntas: minhasPerguntas,
    armadilhas: armadilhas,
    depois: depois,
    temas: novosTemas,
  );

  int? get diasAte {
    if (data == null) return null;
    final int dias = (data!.difference(DateTime.now()).inHours / 24).ceil();
    return dias < 0 ? 0 : dias;
  }

  factory Entrevista.deJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? abertura =
        json['abertura'] as Map<String, dynamic>?;
    return Entrevista(
      id: json['id'] as String,
      empresa: json['empresa'] as String,
      vaga: json['vaga'] as String? ?? '',
      etapa: json['etapa'] as String? ?? '',
      quando: json['quando'] as String? ?? '',
      situacao: json['situacao'] as String? ?? '',
      objetivo: json['objetivo'] as String? ?? '',
      data: json['data'] == null
          ? null
          : DateTime.parse('${json['data']} 09:00:00'),
      abertura: abertura == null
          ? null
          : Abertura(
              nota: abertura['nota'] as String? ?? '',
              texto: abertura['texto'] as String? ?? '',
            ),
      contexto: (json['contexto'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic item) => CardResumo.deJson(<String, dynamic>{
              ...item as Map<String, dynamic>,
              'id': 'contexto',
              'rotulo': (item)['titulo'],
            }),
          )
          .toList(),
      historias: (json['historias'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic item) => Historia.deJson(item as Map<String, dynamic>))
          .toList(),
      perguntas: (json['perguntas'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic item) =>
                PerguntaDeEntrevista.deJson(item as Map<String, dynamic>),
          )
          .toList(),
      minhasPerguntas:
          (json['minhasPerguntas'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>(),
      armadilhas: (json['armadilhas'] as List<dynamic>? ?? <dynamic>[])
          .cast<String>(),
      depois: (json['depois'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
      temas: const <Tema>[],
      aula: json['aula'] == null
          ? null
          : AulaEmVideo.deJson(json['aula'] as Map<String, dynamic>),
    );
  }
}
