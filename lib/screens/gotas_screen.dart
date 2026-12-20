import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../services/configuracao_service.dart';
import '../services/conteudo_service.dart';
import '../services/correcao_service.dart';
import '../services/gotas.dart';
import '../services/progresso_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'configuracao_screen.dart';

class GotasScreen extends StatefulWidget {
  const GotasScreen({super.key, required this.concursoId});

  final String concursoId;

  @override
  State<GotasScreen> createState() => _GotasScreenState();
}

class _GotasScreenState extends State<GotasScreen> {
  final AudioPlayer _tocador = AudioPlayer();
  final Map<int, Uint8List> _audios = <int, Uint8List>{};
  JanelaDeEstudo _janela = JanelaDeEstudo.caminhada;
  Gota? _gota;
  int _faixaAtual = 0;
  bool _gerando = false;
  bool _tocando = false;
  String? _falha;
  StreamSubscription<void>? _aoTerminar;

  @override
  void initState() {
    super.initState();
    _montar();
    _aoTerminar = _tocador.onPlayerComplete.listen((_) => _proxima());
  }

  @override
  void dispose() {
    _aoTerminar?.cancel();
    _tocador.dispose();
    super.dispose();
  }

  void _montar() {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final List<Tema> temas = conteudo.concursos
        .firstWhere(
          (Concurso concurso) => concurso.id == widget.concursoId,
          orElse: () => conteudo.concursos.first,
        )
        .temas;
    setState(() {
      _gota = Gotas.montar(
        janela: _janela,
        temas: temas,
        progresso: context.read<ProgressoService>(),
      );
      _audios.clear();
      _faixaAtual = 0;
      _falha = null;
    });
  }

  Future<void> _gerarEtocar() async {
    final Gota? gota = _gota;
    if (gota == null || gota.faixas.isEmpty) return;

    if (!context.read<ConfiguracaoService>().configurado) {
      final bool? configurou = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(builder: (_) => const ConfiguracaoScreen()),
      );
      if (configurou != true || !mounted) return;
    }

    setState(() {
      _gerando = true;
      _falha = null;
    });

    try {
      await _garantirFaixa(0);
      if (!mounted) return;
      setState(() => _gerando = false);
      await _tocarFaixa(0);
      unawaited(_gerarRestante());
    } on FalhaDeCorrecao catch (falha) {
      if (!mounted) return;
      setState(() {
        _gerando = false;
        _falha = falha.mensagem;
      });
    } catch (erro) {
      if (!mounted) return;
      setState(() {
        _gerando = false;
        _falha = 'Não consegui gerar o áudio: $erro';
      });
    }
  }

  Future<void> _gerarRestante() async {
    final Gota? gota = _gota;
    if (gota == null) return;
    for (int indice = 1; indice < gota.faixas.length; indice++) {
      if (!mounted) return;
      try {
        await _garantirFaixa(indice);
        if (mounted) setState(() {});
      } catch (erro) {
        if (mounted) {
          setState(() => _falha = 'Faixa ${indice + 1} falhou: $erro');
        }
        return;
      }
    }
  }

  Future<void> _garantirFaixa(int indice) async {
    if (_audios.containsKey(indice)) return;
    final Faixa faixa = _gota!.faixas[indice];
    final List<int> bytes = await context.read<CorrecaoService>().gerarAudio(
      roteiro: faixa.texto,
      voz: 'alloy',
    );
    _audios[indice] = Uint8List.fromList(bytes);
  }

  Future<void> _tocarFaixa(int indice) async {
    final Uint8List? audio = _audios[indice];
    if (audio == null) return;
    setState(() {
      _faixaAtual = indice;
      _tocando = true;
    });
    await _tocador.play(BytesSource(audio));
  }

  Future<void> _alternar() async {
    if (_tocando) {
      await _tocador.pause();
      setState(() => _tocando = false);
      return;
    }
    if (_audios.containsKey(_faixaAtual)) {
      await _tocador.resume();
      setState(() => _tocando = true);
    }
  }

  Future<void> _proxima() async {
    final int seguinte = _faixaAtual + 1;
    if (_gota == null || seguinte >= _gota!.faixas.length) {
      setState(() => _tocando = false);
      return;
    }
    if (!_audios.containsKey(seguinte)) {
      setState(() => _gerando = true);
      try {
        await _garantirFaixa(seguinte);
      } catch (_) {
        if (mounted) setState(() => _gerando = false);
        return;
      }
      if (!mounted) return;
      setState(() => _gerando = false);
    }
    await _tocarFaixa(seguinte);
  }

  @override
  Widget build(BuildContext context) {
    final Gota? gota = _gota;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gotas de áudio', style: TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
          children: <Widget>[
            Row(
              children: JanelaDeEstudo.values.map((JanelaDeEstudo janela) {
                final bool ativa = janela == _janela;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: janela == JanelaDeEstudo.values.first ? 10 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _janela = janela);
                        _montar();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: ativa
                              ? AppColors.roxoFundo
                              : AppColors.fundoCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ativa ? AppColors.roxo : AppColors.borda,
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              janela.duracao.inMinutes >= 60
                                  ? '1 hora'
                                  : '${janela.duracao.inMinutes} min',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: ativa
                                    ? AppColors.roxoClaro
                                    : AppColors.texto,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              janela.titulo,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textoFraco,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (gota != null) ...<Widget>[
              CartaoDeEstudo(
                rotulo: 'O que entrou nesta gota',
                titulo: gota.questoesEmAberto == 0
                    ? 'Temas que você menos treinou'
                    : gota.questoesEmAberto == 1
                    ? 'A questão que você errou na última tentativa'
                    : '${gota.questoesEmAberto} questões erradas na última tentativa',
                itens: <String>[
                  '${gota.faixas.length} faixas, cerca de ${gota.duracaoEstimada.inMinutes} minutos de áudio.',
                  'Temas na ordem: ${gota.temasCobertos.take(6).join(', ')}${gota.temasCobertos.length > 6 ? ' e mais ${gota.temasCobertos.length - 6}' : ''}.',
                  'Gerar o áudio custa cerca de ${_dolar(gota.custoEstimadoEmDolares)} na sua conta de TTS.',
                ],
                destaque: true,
              ),
              if (_falha != null) ...<Widget>[
                const SizedBox(height: 12),
                CartaoDeEstudo(
                  rotulo: 'Deu problema',
                  texto: _falha!,
                  alerta: true,
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                'Faixas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              ...gota.faixas.asMap().entries.map(
                (MapEntry<int, Faixa> entrada) => LinhaDeLista(
                  marcador: '${entrada.key + 1}',
                  titulo: entrada.key == _faixaAtual && _tocando
                      ? 'Tocando agora'
                      : 'Cerca de ${entrada.value.duracaoEstimada.inMinutes} minutos',
                  subtitulo: _resumo(entrada.value.texto),
                  direita: _audios.containsKey(entrada.key)
                      ? 'pronta'
                      : 'pendente',
                  corDaDireita: _audios.containsKey(entrada.key)
                      ? AppColors.verde
                      : AppColors.textoFraco,
                  aoTocar: _audios.containsKey(entrada.key)
                      ? () => _tocarFaixa(entrada.key)
                      : null,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'O roteiro inteiro',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.fundoCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borda),
                ),
                child: SelectableText(
                  gota.faixas.map((Faixa faixa) => faixa.texto).join('\n\n'),
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (_audios.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: BotaoGrande(
                        titulo: _tocando ? 'Pausar' : 'Continuar',
                        centralizado: true,
                        aoTocar: _alternar,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BotaoGrande(
                        titulo: 'Próxima faixa',
                        centralizado: true,
                        aoTocar: _proxima,
                      ),
                    ),
                  ],
                ),
              ),
            BotaoGrande(
              titulo: _gerando
                  ? 'Gerando o áudio'
                  : _audios.isEmpty
                  ? 'Gerar e tocar'
                  : 'Gerar de novo',
              subtitulo: _gerando ? null : 'usa a sua conta de TTS',
              centralizado: true,
              destaque: true,
              aoTocar: _gerando ? null : _gerarEtocar,
            ),
          ],
        ),
      ),
    );
  }

  String _dolar(double valor) =>
      'US\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

  String _resumo(String texto) {
    final String limpo = texto.replaceAll('\n', ' ').trim();
    return limpo.length <= 70 ? limpo : '${limpo.substring(0, 70)}...';
  }
}
