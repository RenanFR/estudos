import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../services/progresso_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'simulado_screen.dart';
import 'tema_screen.dart';

class ErrosScreen extends StatelessWidget {
  const ErrosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final ProgressoService progresso = context.watch<ProgressoService>();
    final List<String> ids = progresso.idsEmAberto;

    final Map<String, List<Questao>> porTema = <String, List<Questao>>{};
    final Map<String, Tema> temasPorId = <String, Tema>{};
    for (final Tema tema in conteudo.todosOsTemas) {
      for (final Questao questao in tema.questoes) {
        if (!ids.contains(questao.id)) continue;
        porTema.putIfAbsent(tema.id, () => <Questao>[]).add(questao);
        temasPorId[tema.id] = tema;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Erros em aberto')),
      body: SafeArea(
        child: ids.isEmpty
            ? const Center(
                child: Text(
                  'Nada em aberto.',
                  style: TextStyle(color: AppColors.textoFraco),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                children: <Widget>[
                  const Text(
                    'Questões cuja última tentativa você errou. Elas saem daqui quando você acerta.',
                    style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
                  ),
                  const SizedBox(height: 16),
                  ...porTema.entries.map(
                    (MapEntry<String, List<Questao>> entrada) => LinhaDeLista(
                      marcador: '${entrada.value.length}',
                      titulo: temasPorId[entrada.key]!.titulo,
                      subtitulo: entrada.value.length == 1
                          ? '1 questão errada'
                          : '${entrada.value.length} questões erradas',
                      aoTocar: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TemaScreen(temaId: entrada.key),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: ids.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: BotaoGrande(
                titulo: 'Refazer os ${ids.length} erros',
                destaque: true,
                centralizado: true,
                aoTocar: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => SimuladoScreen(
                      titulo: 'Refazendo os erros',
                      itens: Simulado.dosErros(conteudo.todosOsTemas, ids),
                      tipo: TipoDeSessao.erros,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
