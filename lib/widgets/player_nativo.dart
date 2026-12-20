import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_colors.dart';
import 'controle_de_video.dart';

class _ControleNativo implements ControleDeVideo {
  _ControleNativo(this._controlador);

  final VideoPlayerController _controlador;

  @override
  void irPara(Duration posicao) {
    _controlador.seekTo(posicao);
    _controlador.play();
  }
}

class PlayerDeVideo extends StatefulWidget {
  const PlayerDeVideo({
    super.key,
    required this.url,
    this.poster,
    this.aoPreparar,
  });

  final String url;
  final String? poster;
  final void Function(ControleDeVideo controle)? aoPreparar;

  @override
  State<PlayerDeVideo> createState() => _PlayerDeVideoState();
}

class _PlayerDeVideoState extends State<PlayerDeVideo> {
  late final VideoPlayerController _controlador;
  bool _pronto = false;

  @override
  void initState() {
    super.initState();
    _controlador = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controlador.initialize().then((_) {
      if (!mounted) return;
      setState(() => _pronto = true);
      widget.aoPreparar?.call(_ControleNativo(_controlador));
    });
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_pronto) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                CircularProgressIndicator(color: AppColors.roxo),
                SizedBox(height: 16),
                Text(
                  'Carregando a aula',
                  style: TextStyle(
                    color: AppColors.texto,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: _controlador.value.aspectRatio,
            child: VideoPlayer(_controlador),
          ),
        ),
        VideoProgressIndicator(
          _controlador,
          allowScrubbing: true,
          colors: const VideoProgressColors(playedColor: AppColors.roxo),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            IconButton(
              onPressed: () => _controlador.seekTo(
                _controlador.value.position - const Duration(seconds: 15),
              ),
              icon: const Icon(Icons.replay_10),
            ),
            IconButton(
              iconSize: 42,
              onPressed: () => setState(() {
                _controlador.value.isPlaying
                    ? _controlador.pause()
                    : _controlador.play();
              }),
              icon: Icon(
                _controlador.value.isPlaying
                    ? Icons.pause_circle
                    : Icons.play_circle,
              ),
            ),
            IconButton(
              onPressed: () => _controlador.seekTo(
                _controlador.value.position + const Duration(seconds: 30),
              ),
              icon: const Icon(Icons.forward_30),
            ),
          ],
        ),
      ],
    );
  }
}
