import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/caso.dart';
import '../models/conteudo.dart';
import '../services/progresso_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import '../widgets/texto_marcado.dart';
import 'caso_screen.dart';
import 'resultado_screen.dart';
import 'tema_screen.dart';

class SimuladoScreen extends StatefulWidget {
  const SimuladoScreen({
    super.key,
    required this.titulo,
    required this.itens,
    required this.tipo,
    this.caso,
  });

  final String titulo;
  final List<ItemDeSimulado> itens;
  final TipoDeSessao tipo;
  final Caso? caso;

  @override
  State<SimuladoScreen> createState() => _SimuladoScreenState();
}

class _SimuladoScreenState extends State<SimuladoScreen> {
  late final List<int?> _marcadas = List<int?>.filled(
    widget.itens.length,
    null,
  );
  late final List<bool> _conferidas = List<bool>.filled(
    widget.itens.length,
    false,
  );
  int _atual = 0;
  Timer? _relogio;
  Duration _restante = RegraDaProva.duracao;

  bool get _comGabarito => widget.tipo != TipoDeSessao.prova;

  @override
  void initState() {
    super.initState();
    if (widget.tipo == TipoDeSessao.prova) {
      _relogio = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        setState(() => _restante -= const Duration(seconds: 1));
        if (_restante.inSeconds <= 0) {
          timer.cancel();
          _finalizar();
        }
      });
    }
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  void _marcar(int posicao) {
    setState(() {
      _marcadas[_atual] = posicao;
      if (widget.tipo == TipoDeSessao.prova &&
          _atual < widget.itens.length - 1) {
        _atual++;
      }
    });
  }

  void _conferir() {
    final ItemDeSimulado item = widget.itens[_atual];
    context.read<ProgressoService>().registrarResposta(
      item.questao.id,
      acertou: _marcadas[_atual] == item.questao.correta,
    );
    setState(() => _conferidas[_atual] = true);
  }

  void _finalizar() {
    _relogio?.cancel();
    final ProgressoService progresso = context.read<ProgressoService>();
    for (int indice = 0; indice < widget.itens.length; indice++) {
      if (widget.tipo == TipoDeSessao.prova || !_conferidas[indice]) {
        if (_marcadas[indice] != null || widget.tipo == TipoDeSessao.prova) {
          progresso.registrarResposta(
            widget.itens[indice].questao.id,
            acertou: _marcadas[indice] == widget.itens[indice].questao.correta,
          );
        }
      }
    }

    final Apuracao apuracao = Simulado.apurar(widget.itens, _marcadas);
    final Duration tempoUsado = RegraDaProva.duracao - _restante;
    if (widget.tipo == TipoDeSessao.prova && widget.caso != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => CasoScreen(
            caso: widget.caso!,
            apuracao: apuracao,
            tempoUsado: tempoUsado,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultadoScreen(
          titulo: widget.titulo,
          apuracao: apuracao,
          ehProva: widget.tipo == TipoDeSessao.prova,
          tempoUsado: tempoUsado,
        ),
      ),
    );
  }

  Future<void> _encerrarAntes() async {
    if (_marcadas.every((int? valor) => valor == null)) {
      Navigator.of(context).pop();
      return;
    }
    _finalizar();
  }

  String _tempo(Duration duracao) {
    final int segundos = duracao.inSeconds < 0 ? 0 : duracao.inSeconds;
    final String minutos = ((segundos % 3600) ~/ 60).toString().padLeft(2, '0');
    final String resto = (segundos % 60).toString().padLeft(2, '0');
    return '${segundos ~/ 3600}:$minutos:$resto';
  }

  @override
  Widget build(BuildContext context) {
    final ItemDeSimulado item = widget.itens[_atual];
    final Questao questao = item.questao;
    final int? marcada = _marcadas[_atual];
    final bool conferida = _conferidas[_atual] && _comGabarito;
    final bool ultima = _atual == widget.itens.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${widget.titulo} · ${_atual + 1} de ${widget.itens.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textoFraco,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.tipo == TipoDeSessao.prova)
                    Text(
                      _tempo(_restante),
                      style: TextStyle(
                        fontSize: 15,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                        color: _restante.inMinutes < 10
                            ? AppColors.vermelho
                            : _restante.inMinutes < 30
                            ? AppColors.ambar
                            : AppColors.textoFraco,
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _encerrarAntes,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.roxoClaro,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Encerrar'),
                    ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: _atual / widget.itens.length,
              minHeight: 4,
              backgroundColor: AppColors.fundoCardAlto,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.roxo),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                children: <Widget>[
                  if (widget.tipo != TipoDeSessao.tema) ...<Widget>[
                    Text(
                      '${item.tema.titulo} · ${item.tema.ehGeral ? 'gerais, peso 1' : 'específicas, peso 2'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textoFraco,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  TextoMarcado(questao.enunciado, tamanho: 18),
                  const SizedBox(height: 18),
                  ...List<Widget>.generate(questao.alternativas.length, (
                    int posicao,
                  ) {
                    return _Alternativa(
                      letra: 'ABCDE'[posicao],
                      texto: questao.alternativas[posicao],
                      marcada: marcada == posicao,
                      certa: conferida && posicao == questao.correta,
                      errada:
                          conferida &&
                          posicao == marcada &&
                          posicao != questao.correta,
                      aoTocar: conferida ? null : () => _marcar(posicao),
                    );
                  }),
                  if (conferida) ...<Widget>[
                    const SizedBox(height: 14),
                    _Explicacao(
                      acertou: marcada == questao.correta,
                      explicacao: questao.explicacao,
                      aoRevisar: questao.card == null
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TemaScreen(
                                  temaId: item.tema.id,
                                  cardEmFoco: questao.card,
                                ),
                              ),
                            ),
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: <Widget>[
                  if (_atual > 0) ...<Widget>[
                    Expanded(
                      child: BotaoGrande(
                        titulo: 'Anterior',
                        centralizado: true,
                        aoTocar: () => setState(() => _atual--),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: _comGabarito && !conferida
                        ? BotaoGrande(
                            titulo: 'Conferir',
                            destaque: true,
                            centralizado: true,
                            aoTocar: marcada == null ? null : _conferir,
                          )
                        : BotaoGrande(
                            titulo: ultima ? 'Finalizar' : 'Próxima',
                            destaque: true,
                            centralizado: true,
                            aoTocar: ultima
                                ? _finalizar
                                : () => setState(() => _atual++),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Alternativa extends StatelessWidget {
  const _Alternativa({
    required this.letra,
    required this.texto,
    required this.marcada,
    required this.certa,
    required this.errada,
    this.aoTocar,
  });

  final String letra;
  final String texto;
  final bool marcada;
  final bool certa;
  final bool errada;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    Color fundo = AppColors.fundoCard;
    Color borda = AppColors.borda;
    Color fundoDaLetra = AppColors.fundoCardAlto;
    Color corDaLetra = AppColors.textoFraco;

    if (certa) {
      fundo = AppColors.verdeFundo;
      borda = AppColors.verde;
      fundoDaLetra = AppColors.verde;
      corDaLetra = const Color(0xFF04170D);
    } else if (errada) {
      fundo = AppColors.vermelhoFundo;
      borda = AppColors.vermelho;
      fundoDaLetra = AppColors.vermelho;
      corDaLetra = Colors.white;
    } else if (marcada) {
      fundo = AppColors.roxoFundo;
      borda = AppColors.roxo;
      fundoDaLetra = AppColors.roxo;
      corDaLetra = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: fundo,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: aoTocar,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borda),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fundoDaLetra,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    letra,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: corDaLetra,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(child: TextoMarcado(texto, alturaDaLinha: 1.45)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Explicacao extends StatelessWidget {
  const _Explicacao({
    required this.acertou,
    required this.explicacao,
    this.aoRevisar,
  });

  final bool acertou;
  final String explicacao;
  final VoidCallback? aoRevisar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: acertou ? const Color(0xFF1F5F41) : const Color(0xFF6A2B30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            acertou ? 'Certo' : 'Errou essa',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: acertou ? AppColors.verde : AppColors.vermelho,
            ),
          ),
          const SizedBox(height: 6),
          TextoMarcado(explicacao),
          if (aoRevisar != null) ...<Widget>[
            const SizedBox(height: 12),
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
