import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../theme/app_colors.dart';
import '../widgets/texto_marcado.dart';
import 'tema_screen.dart';

class ColaScreen extends StatelessWidget {
  const ColaScreen({super.key, this.concursoId, this.temaId});

  final String? concursoId;
  final String? temaId;

  @override
  Widget build(BuildContext context) {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final Concurso concurso = conteudo.concursos.firstWhere(
      (Concurso candidato) => temaId == null
          ? candidato.id == concursoId
          : candidato.temas.any((Tema tema) => tema.id == temaId),
      orElse: () => conteudo.concursos.first,
    );
    final List<Tema> temas = temaId == null
        ? concurso.temas
        : concurso.temas.where((Tema tema) => tema.id == temaId).toList();
    final bool folhaInteira = temaId == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          folhaInteira ? 'Folha de revisão' : 'Folha do tema',
          style: const TextStyle(fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: <Widget>[
            if (folhaInteira)
              const Padding(
                padding: EdgeInsets.only(bottom: 18),
                child: Text(
                  'Tudo o que precisa ser decorado, sem explicação. Para bater o olho na véspera e no corredor antes da prova.',
                  style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
                ),
              ),
            if (!folhaInteira &&
                temas.isNotEmpty &&
                temas.first.diagrama != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SvgPicture.asset(
                  'assets/diagramas/${temas.first.diagrama}',
                ),
              ),
            ...temas.map(
              (Tema tema) =>
                  _BlocoDoTema(tema: tema, mostrarCabecalho: folhaInteira),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlocoDoTema extends StatelessWidget {
  const _BlocoDoTema({required this.tema, required this.mostrarCabecalho});

  final Tema tema;
  final bool mostrarCabecalho;

  @override
  Widget build(BuildContext context) {
    final List<CardResumo> comNumero = tema.cards
        .where((CardResumo card) => (card.titulo ?? '').isNotEmpty)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (mostrarCabecalho)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TemaScreen(temaId: tema.id),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tema.ehGeral
                            ? AppColors.fundoCardAlto
                            : AppColors.roxoFundo,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        tema.numero.toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: tema.ehGeral
                              ? AppColors.textoFraco
                              : AppColors.roxoClaro,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tema.titulo,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.textoFraco,
                    ),
                  ],
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.fundoCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ...comNumero.map(
                  (CardResumo card) => _Linha(
                    rotulo: card.rotulo,
                    valor: card.titulo!,
                    alerta: card.ehPegadinha,
                  ),
                ),
                if (tema.gatilhos.isNotEmpty) ...<Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 10, bottom: 6),
                    child: Text(
                      'SE O ENUNCIADO DISSER',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textoFraco,
                      ),
                    ),
                  ),
                  ...tema.gatilhos.map(
                    (Gatilho gatilho) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            flex: 4,
                            child: Text(
                              _semMarcacao(gatilho.enunciado),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textoFraco,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.arrow_forward,
                              size: 13,
                              color: AppColors.textoFraco,
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: TextoMarcado(
                              gatilho.abre,
                              tamanho: 13,
                              alturaDaLinha: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _semMarcacao(String texto) => texto.replaceAll('**', '');

class _Linha extends StatelessWidget {
  const _Linha({
    required this.rotulo,
    required this.valor,
    required this.alerta,
  });

  final String rotulo;
  final String valor;
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Text(
              rotulo,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: alerta ? AppColors.ambar : AppColors.textoFraco,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 6,
            child: TextoMarcado(valor, tamanho: 14, alturaDaLinha: 1.35),
          ),
        ],
      ),
    );
  }
}
