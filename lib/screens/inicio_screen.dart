import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../models/entrevista.dart';
import '../models/modulo.dart';
import '../services/conteudo_service.dart';
import '../services/progresso_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'configuracao_screen.dart';
import 'concurso_screen.dart';
import 'entrevista_screen.dart';
import 'trabalho_screen.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final ProgressoService progresso = context.watch<ProgressoService>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
          children: <Widget>[
            const Text(
              'Estudos',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Concursos e processos seletivos, no mesmo lugar.',
              style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
            ),
            const SizedBox(height: 18),
            if (progresso.totalDeTentativas > 0)
              _PainelDeAcerto(
                percentual: progresso.percentualGeral!,
                respostas: progresso.totalDeTentativas,
              ),
            const _TituloDeBloco(
              titulo: 'Modo concurso',
              nota: 'editais em que estou inscrito',
            ),
            ...conteudo.concursos.map(
              (Concurso concurso) => LinhaDeLista(
                marcador: '${concurso.diasAteAProva}',
                titulo: concurso.titulo,
                subtitulo: concurso.cargo,
                direita: '${concurso.temas.length} temas',
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ConcursoScreen(concursoId: concurso.id),
                  ),
                ),
              ),
            ),
            const _TituloDeBloco(
              titulo: 'Modo entrevista',
              nota: 'processos seletivos em andamento',
            ),
            ...conteudo.entrevistas.map(
              (Entrevista entrevista) => LinhaDeLista(
                marcador: entrevista.diasAte == null
                    ? '--'
                    : '${entrevista.diasAte}',
                titulo: entrevista.empresa,
                subtitulo: entrevista.vaga,
                direita: entrevista.situacao,
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        EntrevistaScreen(entrevistaId: entrevista.id),
                  ),
                ),
              ),
            ),
            if (conteudo.modulos.isNotEmpty) ...<Widget>[
              const _TituloDeBloco(
                titulo: 'Modo trabalho',
                nota: 'contexto das contas em que estou alocado',
              ),
              ...conteudo.modulos.asMap().entries.map(
                (MapEntry<int, ModuloDeTrabalho> entrada) => LinhaDeLista(
                  marcador: '${entrada.key + 1}',
                  titulo: entrada.value.titulo,
                  subtitulo: entrada.value.subtitulo,
                  direita: entrada.value.restrito ? 'restrito' : 'aberto',
                  corDaDireita: entrada.value.restrito
                      ? AppColors.textoFraco
                      : null,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TrabalhoScreen(),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'O progresso fica neste aparelho. Só o modo trabalho usa conta e servidor.',
              style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => _confirmarZeramento(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.roxoClaro,
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              child: const Text('Zerar o progresso'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => const ConfiguracaoScreen(),
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.roxoClaro,
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              child: const Text('Correção e áudio'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarZeramento(BuildContext context) async {
    final ProgressoService progresso = context.read<ProgressoService>();
    final bool? confirmou = await showDialog<bool>(
      context: context,
      builder: (BuildContext contexto) => AlertDialog(
        backgroundColor: AppColors.fundoCard,
        title: const Text('Zerar o progresso'),
        content: const Text(
          'Isso apaga o histórico de acerto e erro de todas as questões deste aparelho. Não dá para desfazer.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text(
              'Zerar',
              style: TextStyle(color: AppColors.vermelho),
            ),
          ),
        ],
      ),
    );
    if (confirmou ?? false) {
      await progresso.limpar();
    }
  }
}

class _PainelDeAcerto extends StatelessWidget {
  const _PainelDeAcerto({required this.percentual, required this.respostas});

  final int percentual;
  final int respostas;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borda),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          _Numero(valor: '$percentual%', rotulo: 'de acerto acumulado'),
          _Numero(
            valor: '$respostas',
            rotulo: 'respostas registradas',
            alinharADireita: true,
          ),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({
    required this.valor,
    required this.rotulo,
    this.alinharADireita = false,
  });

  final String valor;
  final String rotulo;
  final bool alinharADireita;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alinharADireita
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          valor,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        Text(
          rotulo,
          style: const TextStyle(fontSize: 13, color: AppColors.textoFraco),
        ),
      ],
    );
  }
}

class _TituloDeBloco extends StatelessWidget {
  const _TituloDeBloco({required this.titulo, required this.nota});

  final String titulo;
  final String nota;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            titulo,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              nota,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, color: AppColors.textoFraco),
            ),
          ),
        ],
      ),
    );
  }
}
