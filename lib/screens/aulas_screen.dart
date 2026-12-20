import 'package:flutter/material.dart';
import '../models/conteudo.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'video_screen.dart';

class AulasScreen extends StatelessWidget {
  const AulasScreen({super.key, required this.temas});

  final List<Tema> temas;

  @override
  Widget build(BuildContext context) {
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
            ...temas.map(
              (Tema tema) => LinhaDeLista(
                marcador: tema.numero.toString().padLeft(2, '0'),
                titulo: tema.titulo,
                subtitulo: tema.video!.duracao,
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VideoScreen(
                      titulo: tema.titulo,
                      video: tema.video!,
                      tema: tema,
                    ),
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
