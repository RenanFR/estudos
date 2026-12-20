import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'controle_de_video.dart';

class _ControleWeb implements ControleDeVideo {
  _ControleWeb(this._elemento);

  final web.HTMLVideoElement _elemento;

  @override
  void irPara(Duration posicao) {
    _elemento.currentTime = posicao.inSeconds.toDouble();
    _elemento.play();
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
  late final String _identificador =
      'video-${widget.url.hashCode}-${DateTime.now().microsecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_identificador, (int _) {
      final web.HTMLVideoElement elemento = web.HTMLVideoElement()
        ..src = widget.url
        ..controls = true
        ..preload = 'metadata'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.borderRadius = '14px'
        ..style.backgroundColor = '#000';
      if (widget.poster != null) elemento.poster = widget.poster!;
      elemento.setAttribute('playsinline', 'true');
      elemento.setAttribute('x-webkit-airplay', 'allow');
      elemento.setAttribute('controlslist', 'nodownload');
      widget.aoPreparar?.call(_ControleWeb(elemento));
      return elemento;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: HtmlElementView(viewType: _identificador),
    );
  }
}
