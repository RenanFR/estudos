import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/entrevista.dart';
import '../services/conteudo_service.dart';
import '../services/progresso_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import '../widgets/texto_marcado.dart';
import 'historia_screen.dart';

class TreinoEntrevistaScreen extends StatefulWidget {
  const TreinoEntrevistaScreen({super.key, required this.entrevistaId});

  final String entrevistaId;

  @override
  State<TreinoEntrevistaScreen> createState() => _TreinoEntrevistaScreenState();
}

class _TreinoEntrevistaScreenState extends State<TreinoEntrevistaScreen> {
  late final Entrevista _entrevista = context
      .read<ConteudoService>()
      .entrevistas
      .firstWhere((Entrevista item) => item.id == widget.entrevistaId);
  late final List<PerguntaDeEntrevista> _perguntas = Simulado.embaralhar(
    _entrevista.perguntas,
  );

  int _atual = 0;
  bool _revelado = false;
  int _bem = 0;
  int _faltou = 0;
  bool _encerrado = false;

  void _avaliar({required bool bem}) {
    context.read<ProgressoService>().registrarResposta(
      _perguntas[_atual].id,
      acertou: bem,
    );
    setState(() {
      if (bem) {
        _bem++;
      } else {
        _faltou++;
      }
      if (_atual < _perguntas.length - 1) {
        _atual++;
        _revelado = false;
      } else {
        _encerrado = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_encerrado) return _telaDeFecho();

    final PerguntaDeEntrevista pergunta = _perguntas[_atual];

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
                      '${_entrevista.empresa} · ${_atual + 1} de ${_perguntas.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textoFraco,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _encerrado = true),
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
              value: _atual / _perguntas.length,
              minHeight: 4,
              backgroundColor: AppColors.fundoCardAlto,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.roxo),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                children: <Widget>[
                  Text(
                    pergunta.tipo,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textoFraco,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextoMarcado(pergunta.pergunta, tamanho: 20),
                  const SizedBox(height: 18),
                  if (!_revelado)
                    const CartaoDeEstudo(
                      rotulo: 'Antes de conferir',
                      texto:
                          'Responda em voz alta, inteiro. Resposta que você só pensou não é resposta treinada.',
                    )
                  else ...<Widget>[
                    CartaoDeEstudo(
                      rotulo: 'Os pontos que não podem faltar',
                      itens: pergunta.pontos,
                    ),
                    if (pergunta.fonte != null)
                      CartaoDeEstudo(
                        rotulo: 'De onde sai',
                        texto: pergunta.fonte,
                      ),
                    if (pergunta.armadilha != null)
                      CartaoDeEstudo(
                        rotulo: 'Cuidado',
                        texto: pergunta.armadilha,
                        alerta: true,
                      ),
                    if (pergunta.historia != null)
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HistoriaScreen(
                              entrevistaId: _entrevista.id,
                              historiaId: pergunta.historia!,
                            ),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.roxoFundo,
                          foregroundColor: AppColors.roxoClaro,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Color(0xFF3D3570)),
                          ),
                        ),
                        child: const Text('Abrir a história inteira'),
                      ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _revelado
                  ? Row(
                      children: <Widget>[
                        Expanded(
                          child: BotaoGrande(
                            titulo: 'Faltou ponto',
                            centralizado: true,
                            aoTocar: () => _avaliar(bem: false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BotaoGrande(
                            titulo: 'Mandei bem',
                            destaque: true,
                            centralizado: true,
                            aoTocar: () => _avaliar(bem: true),
                          ),
                        ),
                      ],
                    )
                  : BotaoGrande(
                      titulo: 'Conferir os pontos',
                      destaque: true,
                      centralizado: true,
                      aoTocar: () => setState(() => _revelado = true),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _telaDeFecho() {
    final int total = _bem + _faltou;
    return Scaffold(
      appBar: AppBar(title: const Text('Treino encerrado')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            Center(
              child: Column(
                children: <Widget>[
                  Text(
                    '$_bem/$total',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'perguntas em que você se deu por satisfeito',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const CartaoDeEstudo(
              rotulo: 'O que fazer com isso',
              texto:
                  'As que faltaram ponto você repete amanhã. Entrevista não se decora, se repete até a resposta sair sem procurar a palavra.',
            ),
            const SizedBox(height: 10),
            BotaoGrande(
              titulo: 'Treinar de novo',
              destaque: true,
              centralizado: true,
              aoTocar: () => setState(() {
                _atual = 0;
                _bem = 0;
                _faltou = 0;
                _revelado = false;
                _encerrado = false;
              }),
            ),
          ],
        ),
      ),
    );
  }
}
