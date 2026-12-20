import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import '../widgets/controle_de_video.dart';
import '../widgets/player_de_video.dart';
import 'simulado_screen.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.temaId});

  final String temaId;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  ControleDeVideo? _controle;

  @override
  Widget build(BuildContext context) {
    final Tema? tema = context.read<ConteudoService>().temaPorId(widget.temaId);
    if (tema == null || tema.video == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final AulaEmVideo video = tema.video!;

    return Scaffold(
      appBar: AppBar(
        title: Text(tema.titulo, style: const TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          children: <Widget>[
            PlayerDeVideo(
              url: video.url,
              poster: video.poster,
              aoPreparar: (ControleDeVideo controle) => _controle = controle,
            ),
            const SizedBox(height: 12),
            const Text(
              'Para ver na TV, toque no player e depois no ícone de AirPlay. Se a TV não aparecer, use a Central de Controle do iPhone e o Espelhamento de Tela.',
              style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
            ),
            if (video.capitulos.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              const Text(
                'Capítulos',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              ...video.capitulos.map(
                (Capitulo capitulo) => LinhaDeLista(
                  marcador: _minutos(capitulo.segundo),
                  titulo: capitulo.titulo,
                  aoTocar: () =>
                      _controle?.irPara(Duration(seconds: capitulo.segundo)),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: BotaoGrande(
          titulo: 'Simulado deste tema',
          destaque: true,
          centralizado: true,
          aoTocar: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SimuladoScreen(
                titulo: tema.titulo,
                itens: Simulado.doTema(tema),
                tipo: TipoDeSessao.tema,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _minutos(int segundos) {
    final String resto = (segundos % 60).toString().padLeft(2, '0');
    return '${segundos ~/ 60}:$resto';
  }
}
