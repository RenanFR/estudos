import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/caso.dart';
import '../services/configuracao_service.dart';
import '../services/correcao_service.dart';
import '../services/progresso_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import 'configuracao_screen.dart';
import 'correcao_screen.dart';
import 'resultado_screen.dart';

class CasoScreen extends StatefulWidget {
  const CasoScreen({
    super.key,
    required this.caso,
    this.apuracao,
    this.tempoUsado,
  });

  final Caso caso;
  final Apuracao? apuracao;
  final Duration? tempoUsado;

  @override
  State<CasoScreen> createState() => _CasoScreenState();
}

class _CasoScreenState extends State<CasoScreen> {
  final TextEditingController _texto = TextEditingController();
  final SpeechToText _fala = SpeechToText();
  bool _ditando = false;
  bool _falaDisponivel = false;
  bool _enviando = false;
  String _textoAntesDoDitado = '';
  Timer? _autoSalvamento;

  @override
  void initState() {
    super.initState();
    _texto.text = context.read<ProgressoService>().rascunho(widget.caso.id);
    _texto.addListener(_aoDigitar);
    _prepararFala();
  }

  @override
  void dispose() {
    _autoSalvamento?.cancel();
    _texto.dispose();
    super.dispose();
  }

  Future<void> _prepararFala() async {
    final bool disponivel = await _fala.initialize(
      onStatus: (String estado) {
        if (estado == 'done' || estado == 'notListening') {
          if (mounted) setState(() => _ditando = false);
        }
      },
      onError: (dynamic erro) {
        if (mounted) setState(() => _ditando = false);
      },
    );
    if (mounted) setState(() => _falaDisponivel = disponivel);
  }

  void _aoDigitar() {
    setState(() {});
    _autoSalvamento?.cancel();
    _autoSalvamento = Timer(const Duration(seconds: 2), () {
      context.read<ProgressoService>().guardarRascunho(
        widget.caso.id,
        _texto.text,
      );
    });
  }

  Future<void> _alternarDitado() async {
    if (_ditando) {
      await _fala.stop();
      setState(() => _ditando = false);
      return;
    }
    if (!_falaDisponivel) return;
    _textoAntesDoDitado = _texto.text;
    setState(() => _ditando = true);
    await _fala.listen(
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
        localeId: 'pt_BR',
        autoPunctuation: true,
        pauseFor: const Duration(seconds: 6),
        listenFor: const Duration(minutes: 10),
      ),
      onResult: (SpeechRecognitionResult resultado) {
        final String separador =
            _textoAntesDoDitado.isEmpty || _textoAntesDoDitado.endsWith(' ')
            ? ''
            : ' ';
        _texto.value = TextEditingValue(
          text: '$_textoAntesDoDitado$separador${resultado.recognizedWords}',
          selection: TextSelection.collapsed(
            offset:
                _textoAntesDoDitado.length +
                separador.length +
                resultado.recognizedWords.length,
          ),
        );
      },
    );
  }

  void _pular() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultadoScreen(
          titulo: 'Modo prova',
          apuracao: widget.apuracao!,
          ehProva: true,
          tempoUsado: widget.tempoUsado ?? Duration.zero,
        ),
      ),
    );
  }

  Future<void> _entregar() async {
    final ConfiguracaoService configuracao = context
        .read<ConfiguracaoService>();
    if (!configuracao.configurado) {
      final bool? configurou = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(builder: (_) => const ConfiguracaoScreen()),
      );
      if (configurou != true || !mounted) return;
    }

    setState(() => _enviando = true);
    try {
      final CorrecaoDoCaso correcao = await context
          .read<CorrecaoService>()
          .corrigir(caso: widget.caso, texto: _texto.text);
      if (!mounted) return;
      await context.read<ProgressoService>().guardarRascunho(
        widget.caso.id,
        _texto.text,
      );
      if (!mounted) return;
      if (widget.apuracao != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultadoScreen(
              titulo: 'Modo prova',
              apuracao: widget.apuracao!,
              ehProva: true,
              tempoUsado: widget.tempoUsado ?? Duration.zero,
              caso: widget.caso,
              correcao: correcao,
            ),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => CorrecaoScreen(
              caso: widget.caso,
              texto: _texto.text,
              correcao: correcao,
            ),
          ),
        );
      }
    } on FalhaDeCorrecao catch (falha) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(falha.mensagem)));
    } catch (erro) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não consegui enviar para correção: $erro')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final int linhas = RegraDoEstudoDeCaso.linhasDe(_texto.text);
    final bool estourou = linhas > widget.caso.linhasMaximas;
    final bool temTexto = _texto.text.trim().length > 200;

    if (_enviando) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Estudo de caso', style: TextStyle(fontSize: 18)),
          automaticallyImplyLeading: false,
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(color: AppColors.roxo),
              SizedBox(height: 16),
              Text(
                'Corrigindo pela grade da banca',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.roxoClaro,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'leva até um minuto',
                style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.apuracao == null,
        title: const Text('Estudo de caso', style: TextStyle(fontSize: 18)),
        actions: <Widget>[
          if (widget.apuracao != null)
            TextButton(
              onPressed: _pular,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textoFraco,
              ),
              child: const Text('Pular'),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '$linhas de ${widget.caso.linhasMaximas} linhas',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: estourou ? AppColors.vermelho : AppColors.textoFraco,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          children: <Widget>[
            CartaoDeEstudo(
              rotulo: 'O caso',
              titulo: widget.caso.titulo,
              texto: widget.caso.comando,
            ),
            const SizedBox(height: 12),
            const CartaoDeEstudo(
              rotulo: 'A receita',
              titulo: 'Enquadramento, blocos do comando, fecho',
              itens: <String>[
                '**2 a 3 linhas** nomeando o problema e a norma ou o modelo que o rege.',
                '**Um bloco por pergunta do comando, na ordem do comando.** Em cada um: o que o caso apresenta, o fundamento com nome, e a medida concreta.',
                '**2 a 3 linhas** de fecho, com o resultado esperado. Sem resumo do que já foi dito.',
                'Deixar uma pergunta sem resposta custa mais caro que qualquer deslize de estilo.',
              ],
              destaque: true,
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.fundoCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: estourou
                      ? AppColors.vermelho
                      : const Color(0xFF2A2D3E),
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _texto,
                maxLines: null,
                minLines: 14,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 15, height: 1.5),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText:
                      'Escreva aqui, ou toque no microfone para ditar. No iPhone, o microfone do próprio teclado também funciona.',
                  hintStyle: TextStyle(color: AppColors.textoFraco),
                ),
              ),
            ),
            if (estourou) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'Passou do limite de ${widget.caso.linhasMaximas} linhas. Na prova, isso é perda de pontos.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.vermelho,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _falaDisponivel ? _alternarDitado : null,
                    icon: Icon(_ditando ? Icons.stop : Icons.mic),
                    label: Text(_ditando ? 'Parar o ditado' : 'Ditar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ditando
                          ? AppColors.vermelho
                          : AppColors.roxoClaro,
                      side: BorderSide(
                        color: _ditando
                            ? AppColors.vermelho
                            : const Color(0xFF3D3570),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _texto.text.isEmpty
                        ? null
                        : () => setState(_texto.clear),
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Limpar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textoFraco,
                      side: const BorderSide(color: Color(0xFF2A2D3E)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            if (!_falaDisponivel) ...<Widget>[
              const SizedBox(height: 10),
              const Text(
                'O ditado pelo app não está disponível neste aparelho. No iPhone, use o microfone do teclado.',
                style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: BotaoGrande(
          titulo: widget.apuracao == null
              ? 'Entregar para correção'
              : 'Entregar a prova inteira',
          centralizado: true,
          destaque: true,
          aoTocar: temTexto ? _entregar : null,
        ),
      ),
    );
  }
}
