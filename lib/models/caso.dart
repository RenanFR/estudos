class ItemDeEspelho {
  const ItemDeEspelho({
    required this.id,
    required this.peso,
    required this.ponto,
    required this.temaId,
    required this.cardId,
  });

  factory ItemDeEspelho.deJson(Map<String, dynamic> json) => ItemDeEspelho(
    id: json['id'] as String,
    peso: (json['peso'] as num).toDouble(),
    ponto: json['ponto'] as String,
    temaId: json['tema'] as String?,
    cardId: json['card'] as String?,
  );

  final String id;
  final double peso;
  final String ponto;
  final String? temaId;
  final String? cardId;
}

class Caso {
  const Caso({
    required this.id,
    required this.titulo,
    required this.comando,
    required this.linhasMaximas,
    required this.espelho,
    required this.temas,
    required this.observacao,
  });

  factory Caso.deJson(Map<String, dynamic> json) => Caso(
    id: json['id'] as String,
    titulo: json['titulo'] as String,
    comando: json['comando'] as String,
    linhasMaximas: json['linhasMaximas'] as int? ?? 30,
    espelho: (json['espelho'] as List<dynamic>)
        .map(
          (dynamic item) => ItemDeEspelho.deJson(item as Map<String, dynamic>),
        )
        .toList(),
    temas: (json['temas'] as List<dynamic>? ?? <dynamic>[])
        .map((dynamic tema) => tema as String)
        .toList(),
    observacao: json['observacao'] as String? ?? '',
  );

  final String id;
  final String titulo;
  final String comando;
  final int linhasMaximas;
  final List<ItemDeEspelho> espelho;
  final List<String> temas;
  final String observacao;

  List<String> get perguntasDoComando {
    final RegExp marcador = RegExp(r'(?<=^|\s)([a-e])\)\s');
    final List<String> perguntas = <String>[];
    final List<RegExpMatch> achados = marcador
        .allMatches(comando)
        .toList(growable: false);
    for (int indice = 0; indice < achados.length; indice++) {
      final int inicio = achados[indice].start;
      final int fim = indice + 1 < achados.length
          ? achados[indice + 1].start
          : comando.length;
      perguntas.add(comando.substring(inicio, fim).trim());
    }
    return perguntas;
  }
}

class ParteDaReceita {
  const ParteDaReceita({
    required this.parte,
    required this.situacao,
    required this.trecho,
    required this.comentario,
  });

  factory ParteDaReceita.deJson(Map<String, dynamic> json) => ParteDaReceita(
    parte: json['parte'] as String? ?? '',
    situacao: json['situacao'] as String? ?? 'fraco',
    trecho: json['trecho'] as String? ?? '',
    comentario: json['comentario'] as String? ?? '',
  );

  final String parte;
  final String situacao;
  final String trecho;
  final String comentario;

  bool get atendida => situacao == 'ok';
}

class CriterioAvaliado {
  const CriterioAvaliado({
    required this.nome,
    required this.peso,
    required this.nota,
    required this.comentario,
  });

  factory CriterioAvaliado.deJson(Map<String, dynamic> json) =>
      CriterioAvaliado(
        nome: json['nome'] as String? ?? '',
        peso: (json['peso'] as num? ?? 0).toDouble(),
        nota: (json['nota'] as num? ?? 0).toDouble(),
        comentario: json['comentario'] as String? ?? '',
      );

  final String nome;
  final double peso;
  final double nota;
  final String comentario;

  double get percentual => peso == 0 ? 0 : nota / peso;
}

class ItemDeEspelhoAvaliado {
  const ItemDeEspelhoAvaliado({
    required this.id,
    required this.situacao,
    required this.comentario,
  });

  factory ItemDeEspelhoAvaliado.deJson(Map<String, dynamic> json) =>
      ItemDeEspelhoAvaliado(
        id: json['id'] as String? ?? '',
        situacao: json['situacao'] as String? ?? 'nao',
        comentario: json['comentario'] as String? ?? '',
      );

  final String id;
  final String situacao;
  final String comentario;

  bool get atendido => situacao == 'sim';

  bool get parcial => situacao == 'parcial';
}

class AjusteDeTexto {
  const AjusteDeTexto({
    required this.trecho,
    required this.problema,
    required this.sugestao,
  });

  factory AjusteDeTexto.deJson(Map<String, dynamic> json) => AjusteDeTexto(
    trecho: json['trecho'] as String? ?? '',
    problema: json['problema'] as String? ?? '',
    sugestao: json['sugestao'] as String? ?? '',
  );

  final String trecho;
  final String problema;
  final String sugestao;
}

class CorrecaoDoCaso {
  const CorrecaoDoCaso({
    required this.casoId,
    required this.nota,
    required this.criterios,
    required this.espelho,
    required this.receita,
    required this.ajustes,
    required this.linhasEstimadas,
    required this.veredito,
  });

  factory CorrecaoDoCaso.deJson(String casoId, Map<String, dynamic> json) =>
      CorrecaoDoCaso(
        casoId: casoId,
        nota: (json['nota'] as num? ?? 0).toDouble(),
        criterios: (json['criterios'] as List<dynamic>? ?? <dynamic>[])
            .map(
              (dynamic item) =>
                  CriterioAvaliado.deJson(item as Map<String, dynamic>),
            )
            .toList(),
        espelho: (json['espelho'] as List<dynamic>? ?? <dynamic>[])
            .map(
              (dynamic item) =>
                  ItemDeEspelhoAvaliado.deJson(item as Map<String, dynamic>),
            )
            .toList(),
        receita: (json['receita'] as List<dynamic>? ?? <dynamic>[])
            .map(
              (dynamic item) =>
                  ParteDaReceita.deJson(item as Map<String, dynamic>),
            )
            .toList(),
        ajustes: (json['ajustes'] as List<dynamic>? ?? <dynamic>[])
            .map(
              (dynamic item) =>
                  AjusteDeTexto.deJson(item as Map<String, dynamic>),
            )
            .toList(),
        linhasEstimadas: json['linhasEstimadas'] as int? ?? 0,
        veredito: json['veredito'] as String? ?? '',
      );

  final String casoId;
  final double nota;
  final List<CriterioAvaliado> criterios;
  final List<ItemDeEspelhoAvaliado> espelho;
  final List<ParteDaReceita> receita;
  final List<AjusteDeTexto> ajustes;
  final int linhasEstimadas;
  final String veredito;

  static const double notaMinima = 5;

  bool get habilitado => nota >= notaMinima;

  ItemDeEspelhoAvaliado? avaliacaoDe(String itemId) {
    for (final ItemDeEspelhoAvaliado avaliado in espelho) {
      if (avaliado.id == itemId) return avaliado;
    }
    return null;
  }
}

class RegraDoEstudoDeCaso {
  const RegraDoEstudoDeCaso._();

  static const int caracteresPorLinha = 70;
  static const double notaMinima = 5;
  static const int posicoesCorrigidas = 100;

  static int linhasDe(String texto) {
    final String limpo = texto.trim();
    if (limpo.isEmpty) return 0;
    int linhas = 0;
    for (final String paragrafo in limpo.split('\n')) {
      final String conteudo = paragrafo.trim();
      if (conteudo.isEmpty) continue;
      linhas += (conteudo.length / caracteresPorLinha).ceil();
    }
    return linhas;
  }
}
