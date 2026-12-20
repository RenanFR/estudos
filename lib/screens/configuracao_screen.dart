import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/configuracao_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cartoes.dart';

class ConfiguracaoScreen extends StatefulWidget {
  const ConfiguracaoScreen({super.key});

  @override
  State<ConfiguracaoScreen> createState() => _ConfiguracaoScreenState();
}

class _ConfiguracaoScreenState extends State<ConfiguracaoScreen> {
  late final TextEditingController _endereco;
  late final TextEditingController _senha;

  @override
  void initState() {
    super.initState();
    final ConfiguracaoService configuracao = context
        .read<ConfiguracaoService>();
    _endereco = TextEditingController(text: configuracao.endereco);
    _senha = TextEditingController(text: configuracao.senha);
  }

  @override
  void dispose() {
    _endereco.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    await context.read<ConfiguracaoService>().guardar(
      endereco: _endereco.text,
      senha: _senha.text,
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Correção e áudio', style: TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          children: <Widget>[
            const CartaoDeEstudo(
              rotulo: 'Por que isso existe',
              titulo: 'A chave não mora no app',
              texto:
                  'A correção do estudo de caso e a geração dos áudios passam por um serviço seu, que guarda a chave. O app só conhece o endereço e a senha que você digita aqui, e eles ficam neste aparelho. Sem isso, qualquer pessoa que abrisse o site usaria a sua conta.',
            ),
            const SizedBox(height: 16),
            _Campo(
              rotulo: 'Endereço do serviço',
              controlador: _endereco,
              dica: 'https://alguma-coisa.lambda-url.us-east-1.on.aws',
            ),
            const SizedBox(height: 14),
            _Campo(
              rotulo: 'Senha',
              controlador: _senha,
              dica: 'a mesma que está configurada no serviço',
              escondido: true,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: BotaoGrande(
          titulo: 'Guardar',
          centralizado: true,
          destaque: true,
          aoTocar: _guardar,
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({
    required this.rotulo,
    required this.controlador,
    required this.dica,
    this.escondido = false,
  });

  final String rotulo;
  final TextEditingController controlador;
  final String dica;
  final bool escondido;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          rotulo.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            color: AppColors.textoFraco,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.fundoCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borda),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: controlador,
            obscureText: escondido,
            autocorrect: false,
            enableSuggestions: false,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: dica,
              hintStyle: const TextStyle(
                color: AppColors.textoFraco,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
