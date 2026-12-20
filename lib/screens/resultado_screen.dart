import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/conteudo_service.dart';
import '../services/progresso_service.dart';
import '../services/simulado.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';
import '../widgets/texto_marcado.dart';
import 'simulado_screen.dart';
import 'tema_screen.dart';

class ResultadoScreen extends StatelessWidget {
  const ResultadoScreen({
    super.key,
    required this.titulo,
    required this.apuracao,
    required this.ehProva,
    required this.tempoUsado,
  });

  final String titulo;
  final Apuracao apuracao;
  final bool ehProva;
  final Duration tempoUsado;

  @override
  Widget build(BuildContext context) {
    final ProgressoService progresso = context.watch<ProgressoService>();
    final List<String> emAberto = progresso.idsEmAberto;

    return Scaffold(
      appBar: AppBar(title: Text(titulo, style: const TextStyle(fontSize: 18))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          children: <Widget>[
            Center(
              child: Column(
                children: <Widget>[
                  Text(
                    apuracao.nota.toStringAsFixed(2).replaceAll('.', ','),
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  const Text(
                    'nota ponderada, de zero a dez',
                    style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
                  ),
                ],
              ),
            ),
            if (ehProva) ...<Widget>[
              const SizedBox(height: 12),
              Center(
                child: Text(
                  apuracao.aprovado
                      ? 'Passaria para a correção do estudo de caso'
                      : 'Reprovado pelas regras do edital',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: apuracao.aprovado
                        ? AppColors.verde
                        : AppColors.vermelho,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.fundoCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borda),
              ),
              child: Column(
                children: <Widget>[
                  _Linha(
                    rotulo: 'Específicas (peso 2)',
                    valor:
                        '${apuracao.especificasCertas} de ${apuracao.especificas}${ehProva ? ', piso ${RegraDaProva.pisoEspecificas}' : ''}',
                  ),
                  _Linha(
                    rotulo: 'Gerais (peso 1)',
                    valor:
                        '${apuracao.geraisCertas} de ${apuracao.gerais}${ehProva ? ', piso ${RegraDaProva.pisoGerais}' : ''}',
                  ),
                  _Linha(
                    rotulo: 'Pontos ponderados',
                    valor: '${apuracao.pontos} de ${apuracao.pontosPossiveis}',
                  ),
                  if (ehProva)
                    _Linha(
                      rotulo: 'Tempo usado',
                      valor:
                          '${tempoUsado.inHours}h${(tempoUsado.inMinutes % 60).toString().padLeft(2, '0')}',
                      ultima: true,
                    ),
                ],
              ),
            ),
            if (ehProva && !apuracao.aprovado) ...<Widget>[
              const SizedBox(height: 14),
              CartaoDeEstudo(
                rotulo: 'Por que reprovou',
                texto: '${apuracao.motivosDaReprovacao.join('; ')}.',
                alerta: true,
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Erros (${apuracao.erros.length})',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            if (apuracao.erros.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Zerou os erros nessa rodada.',
                    style: TextStyle(color: AppColors.textoFraco),
                  ),
                ),
              )
            else
              ...apuracao.erros.map(
                (ErroApurado erro) => _CartaoDeErro(erro: erro),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: BotaoGrande(
                titulo: 'Início',
                centralizado: true,
                aoTocar: () => Navigator.of(
                  context,
                ).popUntil((Route<void> rota) => rota.isFirst),
              ),
            ),
            if (apuracao.erros.isNotEmpty) ...<Widget>[
              const SizedBox(width: 10),
              Expanded(
                child: BotaoGrande(
                  titulo: 'Refazer os erros',
                  destaque: true,
                  centralizado: true,
                  aoTocar: () {
                    final ConteudoService conteudo = context
                        .read<ConteudoService>();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => SimuladoScreen(
                          titulo: 'Refazendo os erros',
                          itens: Simulado.dosErros(
                            conteudo.todosOsTemas,
                            emAberto,
                          ),
                          tipo: TipoDeSessao.erros,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.rotulo,
    required this.valor,
    this.ultima = false,
  });

  final String rotulo;
  final String valor;
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: ultima
            ? null
            : const Border(bottom: BorderSide(color: AppColors.borda)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            rotulo,
            style: const TextStyle(fontSize: 15, color: AppColors.textoFraco),
          ),
          Text(
            valor,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _CartaoDeErro extends StatelessWidget {
  const _CartaoDeErro({required this.erro});

  final ErroApurado erro;

  @override
  Widget build(BuildContext context) {
    final String letraMarcada = erro.marcada == null
        ? 'em branco'
        : 'ABCDE'[erro.marcada!];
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
            erro.item.tema.titulo,
            style: const TextStyle(fontSize: 13, color: AppColors.textoFraco),
          ),
          const SizedBox(height: 8),
          TextoMarcado(erro.item.questao.enunciado),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 14, height: 1.45),
              children: <TextSpan>[
                TextSpan(
                  text: erro.marcada == null
                      ? 'Em branco. '
                      : 'Você marcou $letraMarcada. ',
                  style: const TextStyle(color: AppColors.vermelho),
                ),
                TextSpan(
                  text:
                      'Certa: ${'ABCDE'[erro.item.questao.correta]}, ${erro.item.questao.alternativas[erro.item.questao.correta].replaceAll('**', '')}',
                  style: const TextStyle(color: AppColors.verde),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextoMarcado(erro.item.questao.explicacao),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TemaScreen(
                  temaId: erro.item.tema.id,
                  cardEmFoco: erro.item.questao.card,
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
            child: const Text('Revisar o material deste ponto'),
          ),
        ],
      ),
    );
  }
}
