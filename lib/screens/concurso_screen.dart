import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../services/progresso_service.dart';
import '../models/caso.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'aulas_screen.dart';
import 'caso_screen.dart';
import 'cola_screen.dart';
import 'erros_screen.dart';
import 'gotas_screen.dart';
import 'simulado_screen.dart';
import 'tema_screen.dart';

class ConcursoScreen extends StatelessWidget {
  const ConcursoScreen({super.key, required this.concursoId});

  final String concursoId;

  @override
  Widget build(BuildContext context) {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final ProgressoService progresso = context.watch<ProgressoService>();
    final Concurso concurso = conteudo.concursos.firstWhere(
      (Concurso item) => item.id == concursoId,
    );
    final List<String> emAberto = progresso.idsEmAberto;

    return Scaffold(
      appBar: AppBar(title: Text(concurso.titulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            Text(
              '${concurso.cargo}. ${concurso.situacao}.',
              style: const TextStyle(fontSize: 14, color: AppColors.textoFraco),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.fundoCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borda),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${concurso.diasAteAProva}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'dias até ${_dataCurta(concurso.prova)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textoFraco,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        progresso.percentualGeral == null
                            ? '--'
                            : '${progresso.percentualGeral}%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${progresso.totalDeTentativas} de ${concurso.totalDeQuestoes} questões',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textoFraco,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BotaoGrande(
              titulo: 'Modo prova',
              subtitulo: concurso.formatoDaProva,
              destaque: true,
              aoTocar: () => _abrirModoProva(context, concurso),
            ),
            const SizedBox(height: 10),
            BotaoGrande(
              titulo: 'Refazer os erros',
              subtitulo: emAberto.isEmpty
                  ? 'Nenhum erro em aberto'
                  : emAberto.length == 1
                  ? 'Uma questão errada na última tentativa'
                  : '${emAberto.length} questões erradas na última tentativa',
              aoTocar: emAberto.isEmpty
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ErrosScreen(),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            BotaoGrande(
              titulo: 'Folha de revisão',
              subtitulo:
                  'os ${concurso.temas.length} temas condensados, sem explicação, para a véspera',
              aoTocar: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ColaScreen(concursoId: concurso.id),
                ),
              ),
            ),
            const SizedBox(height: 10),
            BotaoGrande(
              titulo: 'Gotas de áudio',
              subtitulo:
                  'revisão falada de 30 minutos ou 1 hora, montada pelos seus erros',
              aoTocar: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GotasScreen(concursoId: concurso.id),
                ),
              ),
            ),
            if (concurso.casos.isNotEmpty) ...<Widget>[
              const SizedBox(height: 22),
              const Text(
                'Estudo de caso',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                '30 linhas, nota de 0 a 10, elimina abaixo de 5,00. Só os 100 primeiros têm o caso corrigido.',
                style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
              ),
              const SizedBox(height: 10),
              ...concurso.casos.map(
                (Caso caso) => LinhaDeLista(
                  marcador: 'EC',
                  titulo: caso.titulo,
                  subtitulo:
                      '${caso.espelho.length} itens no espelho · ${caso.linhasMaximas} linhas',
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CasoScreen(caso: caso),
                    ),
                  ),
                ),
              ),
            ],
            if (concurso.aulasEmVideo.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              BotaoGrande(
                titulo: 'Aulas em vídeo',
                subtitulo: concurso.aulasEmVideo.length == 1
                    ? 'Uma aula, com AirPlay para assistir na TV'
                    : '${concurso.aulasEmVideo.length} aulas, com AirPlay para assistir na TV',
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AulasScreen(concursoId: concurso.id),
                  ),
                ),
              ),
            ],
            _ListaDeTemas(
              titulo: 'Específicas',
              nota: 'peso 2, 75% da nota',
              temas: concurso.temas
                  .where((Tema tema) => !tema.ehGeral)
                  .toList(),
            ),
            _ListaDeTemas(
              titulo: 'Gerais',
              nota: 'peso 1, só eliminam',
              temas: concurso.temas.where((Tema tema) => tema.ehGeral).toList(),
            ),
          ],
        ),
      ),
    );
  }

  String _dataCurta(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';

  Future<void> _abrirModoProva(BuildContext context, Concurso concurso) async {
    final bool? comecar = await showDialog<bool>(
      context: context,
      builder: (BuildContext contexto) => AlertDialog(
        backgroundColor: AppColors.fundoCard,
        title: const Text('Modo prova'),
        content: const Text(
          '60 questões, 36 específicas de peso 2 e 24 gerais de peso 1.\n\n'
          '4 horas e 30 minutos no relógio. Quando zera, encerra sozinho.\n\n'
          'Sem gabarito durante a prova, e dá para voltar e trocar resposta.\n\n'
          'Aprovação exige 12 das 24 gerais, 18 das 36 específicas e média ponderada 6,00.\n\n'
          'No fim entra o estudo de caso, em 30 linhas, que vale de 0 a 10 e elimina abaixo de 5,00.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Agora não'),
          ),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Começar'),
          ),
        ],
      ),
    );

    if (!(comecar ?? false) || !context.mounted) return;

    final List<ItemDeSimulado> itens = Simulado.modoProva(concurso.temas);
    final List<Caso> casos = Simulado.embaralhar(concurso.casos);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SimuladoScreen(
          titulo: 'Modo prova',
          itens: itens,
          tipo: TipoDeSessao.prova,
          caso: casos.isEmpty ? null : casos.first,
        ),
      ),
    );
  }
}

class _ListaDeTemas extends StatelessWidget {
  const _ListaDeTemas({
    required this.titulo,
    required this.nota,
    required this.temas,
  });

  final String titulo;
  final String nota;
  final List<Tema> temas;

  @override
  Widget build(BuildContext context) {
    if (temas.isEmpty) return const SizedBox.shrink();
    final ProgressoService progresso = context.watch<ProgressoService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  nota,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textoFraco,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...temas.map((Tema tema) {
          final DesempenhoDoTema desempenho = progresso.desempenhoDoTema(tema);
          final int? percentual = desempenho.percentual;
          return LinhaDeLista(
            marcador: tema.numero.toString().padLeft(2, '0'),
            titulo: tema.titulo,
            subtitulo: '${tema.aula} · ${tema.questoes.length} questões',
            direita: percentual == null ? '—' : '$percentual%',
            corDaDireita: percentual == null
                ? null
                : (percentual >= 70 ? AppColors.verde : AppColors.vermelho),
            aoTocar: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TemaScreen(temaId: tema.id),
              ),
            ),
          );
        }),
      ],
    );
  }
}
