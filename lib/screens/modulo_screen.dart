import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../models/modulo.dart';
import '../services/conteudo_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'simulado_screen.dart';
import 'tema_screen.dart';

class ModuloScreen extends StatelessWidget {
  const ModuloScreen({super.key, required this.moduloId});

  final String moduloId;

  @override
  Widget build(BuildContext context) {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final ModuloDeTrabalho? modulo = conteudo.moduloPorId(moduloId);
    final ConteudoDeModulo? carregado = conteudo.conteudoDoModulo(moduloId);
    if (modulo == null || carregado == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final List<Tema> temas = carregado.temas;
    final int totalDeQuestoes = temas.fold(
      0,
      (int soma, Tema tema) => soma + tema.questoes.length,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          carregado.titulo.isEmpty ? modulo.titulo : carregado.titulo,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            if (carregado.resumo.isNotEmpty)
              Text(
                carregado.resumo,
                style: const TextStyle(fontSize: 14, height: 1.45),
              ),
            if (carregado.atualizadoEm.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'Acervo atualizado em ${carregado.atualizadoEm}.',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textoFraco,
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (totalDeQuestoes > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SimuladoScreen(
                        titulo: modulo.titulo,
                        itens: Simulado.embaralhar(
                          temas
                              .expand(
                                (Tema tema) => tema.questoes.map(
                                  (Questao questao) => ItemDeSimulado(
                                    questao: questao,
                                    tema: tema,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        tipo: TipoDeSessao.tema,
                      ),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.roxo,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text('Treinar as $totalDeQuestoes perguntas'),
                ),
              ),
            ...temas.map(
              (Tema tema) => LinhaDeLista(
                marcador: '${tema.numero}',
                titulo: tema.titulo,
                subtitulo: tema.bloco,
                direita: '${tema.questoes.length}',
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TemaScreen(temaId: tema.id),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (modulo.restrito)
              const Text(
                'Este conteúdo veio do acervo privado e sai da memória quando a aba fecha.',
                style: TextStyle(fontSize: 12, color: AppColors.textoFraco),
              ),
          ],
        ),
      ),
    );
  }
}
