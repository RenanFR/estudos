import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../models/entrevista.dart';
import '../services/conteudo_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'historia_screen.dart';
import 'treino_entrevista_screen.dart';

class EntrevistaScreen extends StatelessWidget {
  const EntrevistaScreen({super.key, required this.entrevistaId});

  final String entrevistaId;

  @override
  Widget build(BuildContext context) {
    final Entrevista entrevista = context
        .read<ConteudoService>()
        .entrevistas
        .firstWhere((Entrevista item) => item.id == entrevistaId);

    return Scaffold(
      appBar: AppBar(
        title: Text(entrevista.empresa, style: const TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            Text(
              entrevista.vaga,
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entrevista.diasAte == null
                            ? '--'
                            : '${entrevista.diasAte}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'dias até ${entrevista.quando}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textoFraco,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      entrevista.etapa,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textoFraco,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (entrevista.objetivo.isNotEmpty)
              CartaoDeEstudo(
                rotulo: 'O objetivo desta etapa',
                titulo: entrevista.objetivo,
                destaque: true,
                fraseGrande: true,
              ),
            BotaoGrande(
              titulo: 'Treinar as perguntas',
              subtitulo:
                  '${entrevista.perguntas.length} perguntas prováveis, você responde em voz alta e confere os pontos',
              destaque: true,
              aoTocar: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      TreinoEntrevistaScreen(entrevistaId: entrevista.id),
                ),
              ),
            ),
            if (entrevista.abertura != null) ...<Widget>[
              const SizedBox(height: 22),
              const Text(
                'A abertura, pronta',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              CartaoDeEstudo(
                rotulo: entrevista.abertura!.nota,
                texto: entrevista.abertura!.texto,
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Histórias',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            ...List<Widget>.generate(entrevista.historias.length, (int indice) {
              final Historia historia = entrevista.historias[indice];
              return LinhaDeLista(
                marcador: (indice + 1).toString().padLeft(2, '0'),
                titulo: historia.titulo,
                subtitulo: historia.responde,
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HistoriaScreen(
                      entrevistaId: entrevista.id,
                      historiaId: historia.id,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            ...entrevista.contexto.expand(
              (CardResumo card) => <Widget>[
                const SizedBox(height: 10),
                Text(
                  card.titulo ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                CartaoDeEstudo(
                  rotulo: card.ehPegadinha ? 'Atenção' : 'Contexto',
                  texto: card.texto,
                  itens: card.itens,
                  alerta: card.ehPegadinha,
                ),
              ],
            ),
            if (entrevista.minhasPerguntas.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              const Text(
                'As perguntas que eu faço',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              CartaoDeEstudo(
                rotulo: 'No fim da call',
                itens: entrevista.minhasPerguntas,
              ),
            ],
            if (entrevista.armadilhas.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              const Text(
                'Armadilhas minhas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              CartaoDeEstudo(
                rotulo: 'Específicas suas',
                itens: entrevista.armadilhas,
                alerta: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
