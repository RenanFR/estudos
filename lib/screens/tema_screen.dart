import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import '../widgets/texto_marcado.dart';
import 'simulado_screen.dart';
import 'video_screen.dart';

class TemaScreen extends StatefulWidget {
  const TemaScreen({super.key, required this.temaId, this.cardEmFoco});

  final String temaId;
  final String? cardEmFoco;

  @override
  State<TemaScreen> createState() => _TemaScreenState();
}

class _TemaScreenState extends State<TemaScreen> {
  final Map<String, GlobalKey> _chavesDosCards = <String, GlobalKey>{};
  final Set<int> _gatilhosAbertos = <int>{};

  @override
  void initState() {
    super.initState();
    if (widget.cardEmFoco != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _rolarAteOCard());
    }
  }

  void _rolarAteOCard() {
    final GlobalKey? chave = _chavesDosCards[widget.cardEmFoco];
    final BuildContext? contexto = chave?.currentContext;
    if (contexto == null) return;
    Scrollable.ensureVisible(
      contexto,
      duration: const Duration(milliseconds: 350),
      alignment: 0.15,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Tema? tema = context.read<ConteudoService>().temaPorId(widget.temaId);
    if (tema == null) return const Scaffold(body: SizedBox.shrink());

    final List<CardResumo> cards = <CardResumo>[
      if (tema.analogia != null) tema.analogia!,
      ...tema.cards,
    ];
    for (final CardResumo card in cards) {
      _chavesDosCards.putIfAbsent(card.id, () => GlobalKey());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(tema.titulo, style: const TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    tema.aula,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textoFraco,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: tema.peso == 2
                        ? AppColors.roxoFundo
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: tema.peso == 2
                          ? const Color(0xFF3D3570)
                          : AppColors.borda,
                    ),
                  ),
                  child: Text(
                    'peso ${tema.peso}',
                    style: TextStyle(
                      fontSize: 11,
                      color: tema.peso == 2
                          ? AppColors.roxoClaro
                          : AppColors.textoFraco,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (tema.video != null) ...<Widget>[
              BotaoGrande(
                titulo: 'Assistir a aula',
                subtitulo: 'vídeo com os pontos na tela, espelha na TV',
                aoTocar: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VideoScreen(temaId: tema.id),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            ...cards.map(
              (CardResumo card) => KeyedSubtree(
                key: _chavesDosCards[card.id],
                child: CartaoDeEstudo(
                  rotulo: card.rotulo,
                  titulo: card.titulo,
                  texto: card.texto,
                  itens: card.itens,
                  destaque: card.tipo == 'analogia',
                  alerta: card.ehPegadinha,
                  emFoco: widget.cardEmFoco == card.id,
                  fraseGrande: card.tipo == 'analogia',
                ),
              ),
            ),
            if (tema.gatilhos.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              const Text(
                'Do enunciado para o gatilho',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              const Text(
                'Leia a frase chata e responda antes de tocar. É assim que a banca escreve.',
                style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
              ),
              const SizedBox(height: 12),
              ...List<Widget>.generate(
                tema.gatilhos.length,
                (int indice) => _CartaoDeGatilho(
                  gatilho: tema.gatilhos[indice],
                  aberto: _gatilhosAbertos.contains(indice),
                  aoTocar: () => setState(() {
                    if (!_gatilhosAbertos.remove(indice)) {
                      _gatilhosAbertos.add(indice);
                    }
                  }),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: BotaoGrande(
          titulo: 'Simulado deste tema (${tema.questoes.length})',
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
}

class _CartaoDeGatilho extends StatelessWidget {
  const _CartaoDeGatilho({
    required this.gatilho,
    required this.aberto,
    required this.aoTocar,
  });

  final Gatilho gatilho;
  final bool aberto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: aoTocar,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextoMarcado(gatilho.enunciado),
                if (aberto) ...<Widget>[
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: AppColors.borda),
                  const SizedBox(height: 10),
                  Text(
                    'gatilho: ${gatilho.gatilho}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.ambar,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextoMarcado(gatilho.abre, cor: AppColors.roxoClaro),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
