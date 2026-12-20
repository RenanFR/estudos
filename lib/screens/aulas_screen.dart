import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'video_screen.dart';

class AulasScreen extends StatelessWidget {
  const AulasScreen({super.key, required this.concursoId});

  final String concursoId;

  @override
  Widget build(BuildContext context) {
    final Concurso concurso = context
        .read<ConteudoService>()
        .concursos
        .firstWhere((Concurso item) => item.id == concursoId);

    return Scaffold(
      appBar: AppBar(title: const Text('Aulas em vídeo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            const Text(
              'Toque na aula e depois no ícone de AirPlay dentro do player para jogar na TV.',
              style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
            ),
            const SizedBox(height: 16),
            ...concurso.aulasEmVideo.map(
              (Tema tema) => LinhaDeLista(
                marcador: tema.numero.toString().padLeft(2, '0'),
                titulo: tema.titulo,
                subtitulo: tema.video!.duracao,
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VideoScreen(temaId: tema.id),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
