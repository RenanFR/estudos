import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'texto_marcado.dart';

class CartaoDeEstudo extends StatelessWidget {
  const CartaoDeEstudo({
    super.key,
    required this.rotulo,
    this.titulo,
    this.texto,
    this.itens = const <String>[],
    this.destaque = false,
    this.alerta = false,
    this.emFoco = false,
    this.fraseGrande = false,
  });

  final String rotulo;
  final String? titulo;
  final String? texto;
  final List<String> itens;
  final bool destaque;
  final bool alerta;
  final bool emFoco;
  final bool fraseGrande;

  @override
  Widget build(BuildContext context) {
    final Color fundo = alerta
        ? AppColors.ambarFundo
        : destaque
        ? AppColors.roxoFundo
        : AppColors.fundoCard;
    final Color borda = alerta
        ? const Color(0xFF5C3A1B)
        : destaque
        ? const Color(0xFF3A3268)
        : AppColors.borda;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: emFoco ? AppColors.roxo : borda,
          width: emFoco ? 2 : 1,
        ),
        boxShadow: emFoco
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x387F6CF4),
                  blurRadius: 0,
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            rotulo.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
              color: alerta ? AppColors.ambar : AppColors.textoFraco,
            ),
          ),
          const SizedBox(height: 8),
          if (titulo != null && titulo!.isNotEmpty) ...<Widget>[
            TextoMarcado(
              titulo!,
              tamanho: fraseGrande ? 19 : 16,
              alturaDaLinha: 1.4,
            ),
            const SizedBox(height: 8),
          ],
          if (texto != null && texto!.isNotEmpty) TextoMarcado(texto!),
          if (itens.isNotEmpty) ...<Widget>[
            if (texto != null && texto!.isNotEmpty) const SizedBox(height: 10),
            ...itens.map(
              (String item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 7, right: 10),
                      child: SizedBox(
                        width: 5,
                        height: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.textoFraco,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: TextoMarcado(item)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LinhaDeLista extends StatelessWidget {
  const LinhaDeLista({
    super.key,
    required this.marcador,
    required this.titulo,
    this.subtitulo,
    this.direita,
    this.corDaDireita,
    this.aoTocar,
  });

  final String marcador;
  final String titulo;
  final String? subtitulo;
  final String? direita;
  final Color? corDaDireita;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: aoTocar,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borda),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.fundoCardAlto,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    marcador,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textoFraco,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.texto,
                        ),
                      ),
                      if (subtitulo != null &&
                          subtitulo!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          subtitulo!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textoFraco,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (direita != null && direita!.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 10),
                  Text(
                    direita!,
                    style: TextStyle(
                      fontSize: 13,
                      color: corDaDireita ?? AppColors.textoFraco,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BotaoGrande extends StatelessWidget {
  const BotaoGrande({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.destaque = false,
    this.centralizado = false,
    this.aoTocar,
  });

  final String titulo;
  final String? subtitulo;
  final bool destaque;
  final bool centralizado;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final bool ligado = aoTocar != null;
    return Opacity(
      opacity: ligado ? 1 : 0.45,
      child: Material(
        color: destaque ? AppColors.roxo : AppColors.fundoCard,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: aoTocar,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: destaque ? Colors.transparent : AppColors.borda,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: centralizado
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 17,
                    color: AppColors.texto,
                    fontWeight: centralizado
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
                if (subtitulo != null && subtitulo!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    subtitulo!,
                    style: TextStyle(
                      fontSize: 13,
                      color: destaque
                          ? const Color(0xFFE2DBFF)
                          : AppColors.textoFraco,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
