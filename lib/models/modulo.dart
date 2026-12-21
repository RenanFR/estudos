import 'conteudo.dart';

class ModuloDeTrabalho {
  const ModuloDeTrabalho({
    required this.id,
    required this.titulo,
    required this.subtitulo,
    required this.restrito,
    this.chaveNoAcervo,
    this.arquivo,
  });

  final String id;
  final String titulo;
  final String subtitulo;
  final bool restrito;
  final String? chaveNoAcervo;
  final String? arquivo;

  factory ModuloDeTrabalho.deJson(Map<String, dynamic> json) {
    return ModuloDeTrabalho(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      subtitulo: json['subtitulo'] as String? ?? '',
      restrito: json['restrito'] as bool? ?? false,
      chaveNoAcervo: json['modulo'] as String?,
      arquivo: json['arquivo'] as String?,
    );
  }
}

class ConteudoDeModulo {
  const ConteudoDeModulo({
    required this.titulo,
    required this.resumo,
    required this.atualizadoEm,
    required this.temas,
  });

  final String titulo;
  final String resumo;
  final String atualizadoEm;
  final List<Tema> temas;

  factory ConteudoDeModulo.deJson(Map<String, dynamic> json) {
    final List<Tema> temas =
        (json['temas'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic item) => Tema.deJson(item as Map<String, dynamic>))
            .toList();
    temas.sort((Tema um, Tema outro) => um.numero.compareTo(outro.numero));
    return ConteudoDeModulo(
      titulo: json['titulo'] as String? ?? '',
      resumo: json['resumo'] as String? ?? '',
      atualizadoEm: json['atualizado'] as String? ?? '',
      temas: temas,
    );
  }
}
