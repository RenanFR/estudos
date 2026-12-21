import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conteudo.dart';
import '../models/modulo.dart';
import '../services/conteudo_service.dart';
import '../services/modulos_service.dart';
import '../services/sessao_service.dart';
import '../theme/app_colors.dart';
import '../widgets/botao_google.dart';
import '../widgets/cartoes.dart';
import 'modulo_screen.dart';

class TrabalhoScreen extends StatefulWidget {
  const TrabalhoScreen({super.key});

  @override
  State<TrabalhoScreen> createState() => _TrabalhoScreenState();
}

class _TrabalhoScreenState extends State<TrabalhoScreen> {
  final ModulosService _acervo = ModulosService();
  String? _carregando;
  String? _falha;

  @override
  Widget build(BuildContext context) {
    final ConteudoService conteudo = context.read<ConteudoService>();
    final SessaoService sessao = context.watch<SessaoService>();
    final List<ModuloDeTrabalho> modulos = conteudo.modulos;

    return Scaffold(
      appBar: AppBar(title: const Text('Modo trabalho')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: <Widget>[
            const Text(
              'Contexto das contas em que estou alocado. O que é restrito fica fora deste site e só abre depois da entrada com a conta autorizada.',
              style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
            ),
            const SizedBox(height: 16),
            _PainelDeEntrada(
              sessao: sessao,
              aoEntrar: (String idToken) {
                final bool aceitou = sessao.registrar(idToken);
                if (!aceitou && mounted) {
                  setState(
                    () => _falha =
                        'O Google devolveu uma credencial que o app não entendeu.',
                  );
                }
              },
              aoSair: () {
                sessao.sair();
                conteudo.esquecerModulos();
                setState(() => _falha = null);
              },
            ),
            if (_falha != null) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.fundoCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.vermelho),
                ),
                child: Text(
                  _falha!,
                  style: const TextStyle(fontSize: 13, color: AppColors.texto),
                ),
              ),
            ],
            const SizedBox(height: 22),
            if (modulos.isEmpty)
              const Text(
                'Nenhum módulo de trabalho cadastrado ainda.',
                style: TextStyle(fontSize: 14, color: AppColors.textoFraco),
              ),
            ...modulos.asMap().entries.map(
              (MapEntry<int, ModuloDeTrabalho> entrada) => _linhaDoModulo(
                posicao: entrada.key + 1,
                modulo: entrada.value,
                sessao: sessao,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _linhaDoModulo({
    required int posicao,
    required ModuloDeTrabalho modulo,
    required SessaoService sessao,
  }) {
    return LinhaDeLista(
      marcador: '$posicao',
      titulo: modulo.titulo,
      subtitulo: modulo.subtitulo,
      direita: _carregando == modulo.id
          ? 'abrindo'
          : (modulo.restrito && !sessao.autenticado ? 'restrito' : 'abrir'),
      corDaDireita: modulo.restrito && !sessao.autenticado
          ? AppColors.textoFraco
          : null,
      aoTocar: () => _abrir(modulo),
    );
  }

  Future<void> _abrir(ModuloDeTrabalho modulo) async {
    if (_carregando != null) return;
    final ConteudoService conteudo = context.read<ConteudoService>();
    final SessaoService sessao = context.read<SessaoService>();

    final List<Tema> jaCarregados = conteudo.temasDoModulo(modulo.id);
    if (jaCarregados.isNotEmpty) {
      _entrarNoModulo(modulo);
      return;
    }

    if (modulo.restrito && !sessao.autenticado) {
      setState(
        () => _falha =
            'Este módulo é restrito. Entre com a conta autorizada para abrir.',
      );
      return;
    }

    setState(() {
      _carregando = modulo.id;
      _falha = null;
    });

    try {
      final ConteudoDeModulo carregado = modulo.restrito
          ? await _acervo.buscarRestrito(
              chave: modulo.chaveNoAcervo ?? modulo.id,
              idToken: sessao.idToken!,
            )
          : await _acervo.buscarPublico(modulo.arquivo ?? '${modulo.id}.json');
      conteudo.guardarConteudoDoModulo(modulo.id, carregado);
      if (!mounted) return;
      setState(() => _carregando = null);
      _entrarNoModulo(modulo);
    } on FalhaDeAcesso catch (falha) {
      if (!mounted) return;
      setState(() {
        _carregando = null;
        _falha = falha.mensagem;
      });
    } catch (falha) {
      debugPrint('Falha inesperada ao abrir o módulo. Motivo: $falha');
      if (!mounted) return;
      setState(() {
        _carregando = null;
        _falha = 'Não deu para abrir este módulo agora.';
      });
    }
  }

  void _entrarNoModulo(ModuloDeTrabalho modulo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModuloScreen(moduloId: modulo.id),
      ),
    );
  }
}

class _PainelDeEntrada extends StatelessWidget {
  const _PainelDeEntrada({
    required this.sessao,
    required this.aoEntrar,
    required this.aoSair,
  });

  final SessaoService sessao;
  final void Function(String idToken) aoEntrar;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    if (sessao.autenticado) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.fundoCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borda),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    sessao.email ?? 'conta autorizada',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'entrada válida neste navegador',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textoFraco,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: aoSair,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.roxoClaro,
              ),
              child: const Text('Sair'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BotaoDoGoogle(
          clientId: ModulosService.clientIdDoGoogle,
          aoEntrar: aoEntrar,
        ),
        if (BotaoDoGoogle.disponivel) ...<Widget>[
          const SizedBox(height: 10),
          const Text(
            'A entrada só vale enquanto esta aba estiver aberta. Nada do conteúdo restrito fica guardado no aparelho.',
            style: TextStyle(fontSize: 12, color: AppColors.textoFraco),
          ),
        ],
      ],
    );
  }
}
