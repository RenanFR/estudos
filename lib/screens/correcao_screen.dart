import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/caso.dart';
import '../services/conteudo_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import '../widgets/texto_marcado.dart';
import 'tema_screen.dart';

class CorrecaoScreen extends StatelessWidget {
  const CorrecaoScreen({
    super.key,
    required this.caso,
    required this.texto,
    required this.correcao,
  });

  final Caso caso;
  final String texto;
  final CorrecaoDoCaso correcao;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Correção do estudo de caso',
          style: TextStyle(fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          children: <Widget>[
            NotaDoCaso(correcao: correcao),
            const SizedBox(height: 18),
            ...blocosDaCorrecao(context, caso, correcao),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: BotaoGrande(
          titulo: 'Voltar',
          centralizado: true,
          aoTocar: () => Navigator.of(
            context,
          ).popUntil((Route<dynamic> rota) => rota.isFirst),
        ),
      ),
    );
  }
}

class NotaDoCaso extends StatelessWidget {
  const NotaDoCaso({super.key, required this.correcao});

  final CorrecaoDoCaso correcao;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: <Widget>[
          Text(
            correcao.nota.toStringAsFixed(2).replaceAll('.', ','),
            style: const TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          const Text(
            'nota do estudo de caso, de zero a dez',
            style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
          ),
          const SizedBox(height: 10),
          Text(
            correcao.habilitado
                ? 'Habilitado na discursiva, o mínimo é 5,00'
                : 'Não habilitado, o mínimo é 5,00 e elimina',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: correcao.habilitado ? AppColors.verde : AppColors.vermelho,
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> blocosDaCorrecao(
  BuildContext context,
  Caso caso,
  CorrecaoDoCaso correcao,
) {
  final ConteudoService conteudo = context.read<ConteudoService>();
  final List<Widget> blocos = <Widget>[];

  if (correcao.veredito.isNotEmpty) {
    blocos.add(
      CartaoDeEstudo(
        rotulo: 'O veredito',
        texto: correcao.veredito,
        destaque: true,
      ),
    );
    blocos.add(const SizedBox(height: 14));
  }

  if (correcao.criterios.isNotEmpty) {
    blocos.add(
      _Secao(
        titulo: 'Onde a nota foi feita',
        filhos: correcao.criterios
            .map(
              (CriterioAvaliado criterio) =>
                  _LinhaDeCriterio(criterio: criterio),
            )
            .toList(),
      ),
    );
    blocos.add(const SizedBox(height: 14));
  }

  if (correcao.receita.isNotEmpty) {
    blocos.add(
      _Secao(
        titulo: 'Seu texto dentro da receita',
        filhos: correcao.receita
            .map((ParteDaReceita parte) => _ParteDoTexto(parte: parte))
            .toList(),
      ),
    );
    blocos.add(const SizedBox(height: 14));
  }

  if (caso.espelho.isNotEmpty) {
    blocos.add(
      _Secao(
        titulo: 'O espelho de resposta, item a item',
        filhos: caso.espelho.map((ItemDeEspelho item) {
          final ItemDeEspelhoAvaliado? avaliado = correcao.avaliacaoDe(item.id);
          return _ItemDoEspelho(
            item: item,
            avaliado: avaliado,
            aoRevisar: item.temaId == null
                ? null
                : () {
                    if (conteudo.temaPorId(item.temaId!) == null) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TemaScreen(
                          temaId: item.temaId!,
                          cardEmFoco: item.cardId,
                        ),
                      ),
                    );
                  },
          );
        }).toList(),
      ),
    );
    blocos.add(const SizedBox(height: 14));
  }

  if (correcao.ajustes.isNotEmpty) {
    blocos.add(
      _Secao(
        titulo: 'Trechos para reescrever',
        filhos: correcao.ajustes
            .map((AjusteDeTexto ajuste) => _TrechoAjustado(ajuste: ajuste))
            .toList(),
      ),
    );
  }

  return blocos;
}

class _Secao extends StatelessWidget {
  const _Secao({required this.titulo, required this.filhos});

  final String titulo;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          titulo,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ...filhos,
      ],
    );
  }
}

class _LinhaDeCriterio extends StatelessWidget {
  const _LinhaDeCriterio({required this.criterio});

  final CriterioAvaliado criterio;

  @override
  Widget build(BuildContext context) {
    final double percentual = criterio.percentual.clamp(0, 1);
    final Color cor = percentual >= 0.75
        ? AppColors.verde
        : percentual >= 0.5
        ? AppColors.ambar
        : AppColors.vermelho;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  criterio.nome,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${criterio.nota.toStringAsFixed(1).replaceAll('.', ',')} de ${criterio.peso.toStringAsFixed(1).replaceAll('.', ',')}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentual,
              minHeight: 5,
              backgroundColor: AppColors.fundoCardAlto,
              valueColor: AlwaysStoppedAnimation<Color>(cor),
            ),
          ),
          if (criterio.comentario.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            TextoMarcado(criterio.comentario),
          ],
        ],
      ),
    );
  }
}

class _ParteDoTexto extends StatelessWidget {
  const _ParteDoTexto({required this.parte});

  final ParteDaReceita parte;

  @override
  Widget build(BuildContext context) {
    final bool ausente = parte.situacao == 'ausente';
    final Color cor = parte.atendida
        ? AppColors.verde
        : ausente
        ? AppColors.vermelho
        : AppColors.ambar;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                parte.atendida
                    ? Icons.check_circle
                    : ausente
                    ? Icons.cancel
                    : Icons.error,
                size: 18,
                color: cor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  parte.parte,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (parte.trecho.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.fundoCardAlto,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                parte.trecho,
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textoFraco,
                ),
              ),
            ),
          ],
          if (parte.comentario.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            TextoMarcado(parte.comentario),
          ],
        ],
      ),
    );
  }
}

class _ItemDoEspelho extends StatelessWidget {
  const _ItemDoEspelho({
    required this.item,
    required this.avaliado,
    this.aoRevisar,
  });

  final ItemDeEspelho item;
  final ItemDeEspelhoAvaliado? avaliado;
  final VoidCallback? aoRevisar;

  @override
  Widget build(BuildContext context) {
    final bool atendido = avaliado?.atendido ?? false;
    final bool parcial = avaliado?.parcial ?? false;
    final Color cor = atendido
        ? AppColors.verde
        : parcial
        ? AppColors.ambar
        : AppColors.vermelho;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                atendido
                    ? Icons.check_circle
                    : parcial
                    ? Icons.error
                    : Icons.cancel,
                size: 18,
                color: cor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(item.ponto, style: const TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 8),
              Text(
                item.peso.toStringAsFixed(2).replaceAll('.', ','),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cor,
                ),
              ),
            ],
          ),
          if ((avaliado?.comentario ?? '').isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            TextoMarcado(avaliado!.comentario),
          ],
          if (!atendido && aoRevisar != null) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: aoRevisar,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.roxoFundo,
                  foregroundColor: AppColors.roxoClaro,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: Color(0xFF3D3570)),
                  ),
                ),
                child: const Text('Revisar o material deste ponto'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrechoAjustado extends StatelessWidget {
  const _TrechoAjustado({required this.ajuste});

  final AjusteDeTexto ajuste;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            ajuste.trecho,
            style: const TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: AppColors.textoFraco,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ajuste.problema,
            style: const TextStyle(fontSize: 14, color: AppColors.vermelho),
          ),
          const SizedBox(height: 6),
          Text(
            ajuste.sugestao,
            style: const TextStyle(fontSize: 14, color: AppColors.verde),
          ),
        ],
      ),
    );
  }
}
