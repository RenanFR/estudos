import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'screens/inicio_screen.dart';
import 'services/conteudo_service.dart';
import 'services/configuracao_service.dart';
import 'services/correcao_service.dart';
import 'services/progresso_service.dart';
import 'services/sessao_service.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ConteudoService conteudo = ConteudoService();
  final ProgressoService progresso = ProgressoService();
  await Future.wait(<Future<void>>[conteudo.carregar(), progresso.carregar()]);
  final ConfiguracaoService configuracao = ConfiguracaoService(
    await SharedPreferences.getInstance(),
  );

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  runApp(
    MultiProvider(
      providers: <SingleChildWidget>[
        Provider<ConteudoService>.value(value: conteudo),
        Provider<ConfiguracaoService>.value(value: configuracao),
        Provider<CorrecaoService>.value(value: CorrecaoService(configuracao)),
        ChangeNotifierProvider<ProgressoService>.value(value: progresso),
        ChangeNotifierProvider<SessaoService>(
          create: (_) => SessaoService(),
        ),
      ],
      child: const AplicativoDeEstudos(),
    ),
  );
}

class AplicativoDeEstudos extends StatelessWidget {
  const AplicativoDeEstudos({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData base = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'Estudos',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: AppColors.fundo,
        colorScheme: base.colorScheme.copyWith(
          primary: AppColors.roxo,
          surface: AppColors.fundo,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.fundo,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          foregroundColor: AppColors.texto,
        ),
        textTheme: base.textTheme.apply(
          bodyColor: AppColors.texto,
          displayColor: AppColors.texto,
        ),
      ),
      home: const InicioScreen(),
    );
  }
}
