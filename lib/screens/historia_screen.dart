import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/entrevista.dart';
import '../services/conteudo_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';

class HistoriaScreen extends StatelessWidget {
  const HistoriaScreen({
    super.key,
    required this.entrevistaId,
    required this.historiaId,
  });

  final String entrevistaId;
  final String historiaId;

  @override
  Widget build(BuildContext context) {
    final Entrevista entrevista = context
        .read<ConteudoService>()
        .entrevistas
        .firstWhere((Entrevista item) => item.id == entrevistaId);
    final Historia historia = entrevista.historias.firstWhere(
      (Historia item) => item.id == historiaId,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(historia.titulo, style: const TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            Text(
              historia.responde,
              style: const TextStyle(fontSize: 14, color: AppColors.textoFraco),
            ),
            const SizedBox(height: 16),
            if (historia.tese != null)
              CartaoDeEstudo(
                rotulo: 'A tese que abre a resposta',
                titulo: historia.tese,
                destaque: true,
                fraseGrande: true,
              ),
            ...historia.blocos.map(
              (BlocoDeHistoria bloco) => CartaoDeEstudo(
                rotulo: bloco.rotulo,
                texto: bloco.texto,
                itens: bloco.itens,
                alerta: bloco.ehPegadinha,
              ),
            ),
            if (historia.fecho != null)
              CartaoDeEstudo(
                rotulo: 'O fecho',
                titulo: historia.fecho,
                fraseGrande: true,
              ),
          ],
        ),
      ),
    );
  }
}
