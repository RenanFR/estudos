import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../theme/app_colors.dart';

@JS('google.accounts.id.initialize')
external void _iniciarIdentidade(JSObject configuracao);

@JS('google.accounts.id.renderButton')
external void _desenharBotao(web.HTMLElement destino, JSObject aparencia);

@JS('google.accounts.id.disableAutoSelect')
external void _desligarEntradaAutomatica();

extension type _RespostaDoGoogle(JSObject _) implements JSObject {
  external String? get credential;
}

Future<void>? _carregamentoDoScript;

Future<void> _garantirScriptDoGoogle() {
  final Future<void>? emAndamento = _carregamentoDoScript;
  if (emAndamento != null) return emAndamento;

  final Completer<void> aviso = Completer<void>();
  final web.HTMLScriptElement script = web.HTMLScriptElement()
    ..src = 'https://accounts.google.com/gsi/client'
    ..async = true
    ..defer = true;
  script.onLoad.listen((web.Event _) {
    if (!aviso.isCompleted) aviso.complete();
  });
  script.onError.listen((web.Event _) {
    if (!aviso.isCompleted) {
      aviso.completeError(
        StateError('o navegador não conseguiu carregar o login do Google'),
      );
    }
  });
  web.document.head!.appendChild(script);
  return _carregamentoDoScript = aviso.future;
}

class BotaoDoGoogle extends StatefulWidget {
  const BotaoDoGoogle({
    super.key,
    required this.clientId,
    required this.aoEntrar,
  });

  final String clientId;
  final void Function(String idToken) aoEntrar;

  static const bool disponivel = true;

  @override
  State<BotaoDoGoogle> createState() => _BotaoDoGoogleState();
}

class _BotaoDoGoogleState extends State<BotaoDoGoogle> {
  late final String _identificador =
      'entrada-google-${DateTime.now().microsecondsSinceEpoch}';
  late final web.HTMLDivElement _caixa = web.HTMLDivElement()
    ..style.width = '100%'
    ..style.height = '100%';

  String? _falha;
  bool _pronto = false;

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(
      _identificador,
      (int _) => _caixa,
    );
    _preparar();
  }

  Future<void> _preparar() async {
    try {
      await _garantirScriptDoGoogle();
      if (!mounted) return;

      final JSObject configuracao = JSObject();
      configuracao.setProperty('client_id'.toJS, widget.clientId.toJS);
      configuracao.setProperty('auto_select'.toJS, false.toJS);
      configuracao.setProperty('cancel_on_tap_outside'.toJS, true.toJS);
      configuracao.setProperty(
        'callback'.toJS,
        ((_RespostaDoGoogle resposta) {
          final String? token = resposta.credential;
          if (token == null || token.isEmpty) {
            debugPrint('O Google respondeu ao login sem credencial.');
            return;
          }
          widget.aoEntrar(token);
        }).toJS,
      );
      _iniciarIdentidade(configuracao);
      _desligarEntradaAutomatica();

      final JSObject aparencia = JSObject();
      aparencia.setProperty('type'.toJS, 'standard'.toJS);
      aparencia.setProperty('theme'.toJS, 'filled_black'.toJS);
      aparencia.setProperty('size'.toJS, 'large'.toJS);
      aparencia.setProperty('shape'.toJS, 'pill'.toJS);
      aparencia.setProperty('text'.toJS, 'signin_with'.toJS);
      aparencia.setProperty('locale'.toJS, 'pt-BR'.toJS);
      aparencia.setProperty('width'.toJS, 260.toJS);
      _desenharBotao(_caixa, aparencia);

      setState(() => _pronto = true);
    } catch (falha) {
      debugPrint('Não deu para preparar a entrada com o Google. Motivo: $falha');
      if (mounted) setState(() => _falha = '$falha');
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? falha = _falha;
    if (falha != null) {
      return Text(
        'A entrada com o Google não abriu: $falha.',
        style: const TextStyle(fontSize: 13, color: AppColors.textoFraco),
      );
    }
    return Stack(
      children: <Widget>[
        SizedBox(
          height: 48,
          width: 280,
          child: HtmlElementView(viewType: _identificador),
        ),
        if (!_pronto)
          const SizedBox(
            height: 48,
            width: 280,
            child: Row(
              children: <Widget>[
                SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.roxoClaro,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Carregando a entrada do Google',
                  style: TextStyle(fontSize: 13, color: AppColors.textoFraco),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
