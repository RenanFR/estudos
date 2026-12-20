import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class TextoMarcado extends StatelessWidget {
  const TextoMarcado(
    this.texto, {
    super.key,
    this.tamanho = 16,
    this.cor = AppColors.texto,
    this.alturaDaLinha = 1.5,
    this.corDoDestaque = AppColors.roxoClaro,
  });

  final String texto;
  final double tamanho;
  final Color cor;
  final Color corDoDestaque;
  final double alturaDaLinha;

  @override
  Widget build(BuildContext context) {
    final List<TextSpan> pedacos = <TextSpan>[];
    final RegExp marcacao = RegExp(r'\*\*(.+?)\*\*');
    int cursor = 0;

    for (final RegExpMatch achado in marcacao.allMatches(texto)) {
      if (achado.start > cursor) {
        pedacos.add(TextSpan(text: texto.substring(cursor, achado.start)));
      }
      pedacos.add(
        TextSpan(
          text: achado.group(1),
          style: TextStyle(fontWeight: FontWeight.w600, color: corDoDestaque),
        ),
      );
      cursor = achado.end;
    }
    if (cursor < texto.length) {
      pedacos.add(TextSpan(text: texto.substring(cursor)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: tamanho, color: cor, height: alturaDaLinha),
        children: pedacos,
      ),
    );
  }
}
