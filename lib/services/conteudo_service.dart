import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/caso.dart';
import '../models/conteudo.dart';
import '../models/entrevista.dart';
import '../models/modulo.dart';

class ConteudoService {
  List<Concurso> concursos = <Concurso>[];
  List<Entrevista> entrevistas = <Entrevista>[];
  List<ModuloDeTrabalho> modulos = <ModuloDeTrabalho>[];

  final Map<String, ConteudoDeModulo> _conteudoPorModulo =
      <String, ConteudoDeModulo>{};

  Future<void> carregar() async {
    final Map<String, dynamic> indice =
        jsonDecode(await rootBundle.loadString('assets/data/index.json'))
            as Map<String, dynamic>;

    final List<Concurso> concursosCarregados = <Concurso>[];
    for (final dynamic bruto
        in indice['concursos'] as List<dynamic>? ?? <dynamic>[]) {
      final Map<String, dynamic> json = bruto as Map<String, dynamic>;
      final Concurso concurso = Concurso.deJson(json);
      final List<Tema> temas = <Tema>[];
      for (final dynamic arquivo in json['temas'] as List<dynamic>) {
        final Map<String, dynamic> temaJson =
            jsonDecode(
                  await rootBundle.loadString('assets/data/temas/$arquivo'),
                )
                as Map<String, dynamic>;
        temas.add(Tema.deJson(temaJson));
      }
      temas.sort((Tema um, Tema outro) => um.numero.compareTo(outro.numero));
      final List<Caso> casos = <Caso>[];
      for (final dynamic arquivo
          in json['casos'] as List<dynamic>? ?? <dynamic>[]) {
        final Map<String, dynamic> casoJson =
            jsonDecode(
                  await rootBundle.loadString('assets/data/casos/$arquivo'),
                )
                as Map<String, dynamic>;
        casos.add(Caso.deJson(casoJson));
      }
      concursosCarregados.add(concurso.comConteudo(temas, casos));
    }

    final List<Entrevista> entrevistasCarregadas = <Entrevista>[];
    for (final dynamic bruto
        in indice['entrevistas'] as List<dynamic>? ?? <dynamic>[]) {
      final Map<String, dynamic> entrada = bruto as Map<String, dynamic>;
      final String arquivo = entrada['arquivo'] as String;
      final Map<String, dynamic> json =
          jsonDecode(
                await rootBundle.loadString('assets/data/entrevistas/$arquivo'),
              )
              as Map<String, dynamic>;
      final List<Tema> temasDeEngenharia = <Tema>[];
      for (final dynamic nomeDoArquivo
          in entrada['temas'] as List<dynamic>? ?? <dynamic>[]) {
        final Map<String, dynamic> temaJson =
            jsonDecode(
                  await rootBundle.loadString(
                    'assets/data/engenharia/$nomeDoArquivo',
                  ),
                )
                as Map<String, dynamic>;
        temasDeEngenharia.add(Tema.deJson(temaJson));
      }
      temasDeEngenharia.sort(
        (Tema um, Tema outro) => um.numero.compareTo(outro.numero),
      );
      entrevistasCarregadas.add(
        Entrevista.deJson(json).comTemas(temasDeEngenharia),
      );
    }

    modulos = (indice['trabalho'] as List<dynamic>? ?? <dynamic>[])
        .map(
          (dynamic item) =>
              ModuloDeTrabalho.deJson(item as Map<String, dynamic>),
        )
        .toList();

    concursos = concursosCarregados;
    entrevistas = entrevistasCarregadas;
  }

  Tema? temaPorId(String id) {
    for (final Tema tema in todosOsTemas) {
      if (tema.id == id) return tema;
    }
    return null;
  }

  Concurso? concursoDoTema(String temaId) {
    for (final Concurso concurso in concursos) {
      if (concurso.temas.any((Tema tema) => tema.id == temaId)) return concurso;
    }
    return null;
  }

  List<Tema> get todosOsTemas => <Tema>[
    ...concursos.expand((Concurso concurso) => concurso.temas),
    ...entrevistas.expand((Entrevista entrevista) => entrevista.temas),
    ..._conteudoPorModulo.values.expand(
      (ConteudoDeModulo modulo) => modulo.temas,
    ),
  ];

  void guardarConteudoDoModulo(String moduloId, ConteudoDeModulo conteudo) {
    _conteudoPorModulo[moduloId] = conteudo;
  }

  ConteudoDeModulo? conteudoDoModulo(String moduloId) =>
      _conteudoPorModulo[moduloId];

  List<Tema> temasDoModulo(String moduloId) =>
      _conteudoPorModulo[moduloId]?.temas ?? const <Tema>[];

  void esquecerModulos() {
    _conteudoPorModulo.clear();
  }

  ModuloDeTrabalho? moduloPorId(String id) {
    for (final ModuloDeTrabalho modulo in modulos) {
      if (modulo.id == id) return modulo;
    }
    return null;
  }

  Caso? casoPorId(String id) {
    for (final Concurso concurso in concursos) {
      for (final Caso caso in concurso.casos) {
        if (caso.id == id) return caso;
      }
    }
    return null;
  }
}
