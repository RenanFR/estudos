import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class BotaoDoGoogle extends StatelessWidget {
  const BotaoDoGoogle({
    super.key,
    required this.clientId,
    required this.aoEntrar,
  });

  final String clientId;
  final void Function(String idToken) aoEntrar;

  static const bool disponivel = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.fundoCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borda),
      ),
      child: const Text(
        'A entrada com o Google funciona na versão web do app. Abra pelo navegador para liberar os módulos restritos.',
        style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
      ),
    );
  }
}
